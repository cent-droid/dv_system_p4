`ifndef _FSM_MON
`define _FSM_MON

`include "fsm_tr.sv"

class fsm_mon extends uvm_monitor;
  `uvm_component_utils(fsm_mon)

  uvm_analysis_port #(fsm_tr) port;
  virtual dut_if dut_vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    port = new("port", this);
  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!uvm_config_db#(virtual dut_if)::get(this, "", "dut_vif", dut_vif)) begin
      `uvm_fatal("FSM_MON", "No se pudo obtener dut_vif de uvm_config_db")
    end
  endfunction : connect_phase

  task run_phase(uvm_phase phase);
    fsm_tr tr;

    fork
      forever begin
        @(posedge dut_vif.clk);

        // Solo capturamos transacciones cuando el chip ha salido de reset
        if (dut_vif.reset_n === 1'b1) begin
          tr = fsm_tr::type_id::create("tr");
          tr.conv_en = dut_vif.conv_en;
          tr.adc_en  = dut_vif.adc_en;
          tr.cic_en  = dut_vif.cic_en;
          tr.cic_clr = dut_vif.cic_clr;
          tr.fir_en  = dut_vif.fir_en;

          `uvm_info("FSM_MON", $sformatf("Observado: conv_en=%0b | adc_en=%0b cic_en=%0b cic_clr=%0b fir_en=%0b",
                    tr.conv_en, tr.adc_en, tr.cic_en, tr.cic_clr, tr.fir_en), UVM_HIGH)

          // Publicamos la transacción hacia fuera (scoreboard / coverage)
          port.write(tr);
        end
      end
    join_none
  endtask : run_phase

endclass : fsm_mon

`endif // _FSM_MON
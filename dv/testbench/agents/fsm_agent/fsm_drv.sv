`ifndef _FSM_DRV
`define _FSM_DRV

`include "fsm_tr.sv"

class fsm_drv extends uvm_driver #(fsm_tr);
  `uvm_component_utils(fsm_drv)

  virtual dut_if dut_vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!uvm_config_db#(virtual dut_if)::get(this, "", "dut_vif", dut_vif)) begin
      `uvm_fatal("FSM_DRV", "No se pudo obtener dut_vif de uvm_config_db")
    end
  endfunction : connect_phase

  task run_phase(uvm_phase phase);
    fsm_tr tr;

    fork
      forever begin
        // 1. Espera a recibir la siguiente transacción desde el sequencer
        seq_item_port.get_next_item(tr);

        // 2. Aplica la entrada al DUT sincronizada con el reloj
        @(posedge dut_vif.clk);
        dut_vif.conv_en <= tr.conv_en;
        `uvm_info("FSM_DRV", $sformatf("Aplicando conv_en=%0b durante %0d ciclos", tr.conv_en, tr.cycles), UVM_MEDIUM)

        repeat (tr.cycles - 1) @(posedge dut_vif.clk);

        // 3. Avisa al sequencer de que ya ha terminado esta transacción
        seq_item_port.item_done();
      end
    join_none
  endtask : run_phase

endclass : fsm_drv

`endif // _FSM_DRV
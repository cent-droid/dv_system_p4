
`ifndef _FSM_SCB
`define _FSM_SCB

class fsm_scb extends uvm_scoreboard;
  `uvm_component_utils(fsm_scb)

  uvm_tlm_analysis_fifo #(fsm_tr) fifo;   // recibe lo que publica el monitor
  bit          active;                    // modelo de referencia: 0=IDLE, 1=ACTIVE
  int unsigned n_checks;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fifo = new("fifo", this);
  endfunction : build_phase

  task run_phase(uvm_phase phase);
    fsm_tr tr;
    forever begin
      fifo.get(tr);

      // El reset es asincrono: manda sobre el estado del modelo
      if (!tr.reset_n) active = 1'b0;

      // cic_clr no se usa en el RTL: siempre debe valer 0
      scb_out_chk: assert ({tr.adc_en, tr.cic_en, tr.fir_en, tr.cic_clr}
                           === {{3{active}}, 1'b0})
        else `uvm_error("FSM_SCB", $sformatf("Modelo activo=%0b, pero adc_en=%0b cic_en=%0b fir_en=%0b cic_clr=%0b",
                        active, tr.adc_en, tr.cic_en, tr.fir_en, tr.cic_clr))
      n_checks++;

      // Siguiente estado: el conv_en de este flanco se ve en las salidas del siguiente
      if (tr.reset_n) active = tr.conv_en;
    end
  endtask : run_phase

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("FSM_SCB", $sformatf("%0d ciclos comprobados", n_checks), UVM_LOW)
    if (n_checks == 0) `uvm_error("FSM_SCB", "El scoreboard no ha recibido nada")
  endfunction : report_phase
endclass : fsm_scb

`endif // _FSM_SCB
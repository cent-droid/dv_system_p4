`include "environment.sv"

class base_test extends uvm_test;

  environment env;

  `uvm_component_utils(base_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = environment::type_id::create("env", this);
  endfunction : build_phase

  // Muestra el arbol UVM y las conexiones TLM antes de simular
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
    env.m_fsm_agt.driver.seq_item_port.debug_connected_to();
    env.m_fsm_agt.monitor.port.debug_connected_to();
  endfunction : end_of_elaboration_phase

  task wait_reset();
    wait(env.dut_vif.reset_n == 1);
  endtask : wait_reset

  // Reset asincrono: entra a mitad de ciclo y dura n ciclos
  task apply_reset(int unsigned n);
    @(negedge env.dut_vif.clk);
    env.dut_vif.reset_n = 0;
    #1ns;
    async_reset_chk: assert ({env.dut_vif.adc_en, env.dut_vif.cic_en,
                              env.dut_vif.fir_en, env.dut_vif.cic_clr} === 4'b0000)
      else `uvm_error(get_name(), "El reset no ha puesto las salidas a 0 al instante")
    repeat (n) @(negedge env.dut_vif.clk);
    env.dut_vif.reset_n = 1;
  endtask : apply_reset

endclass : base_test

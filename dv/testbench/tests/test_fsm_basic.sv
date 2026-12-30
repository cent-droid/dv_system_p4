class test_fsm_basic extends base_test;
  `uvm_component_utils(test_fsm_basic)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  task run_phase(uvm_phase phase);
    fsm_direct_seq seq;

    phase.raise_objection(this);
    `uvm_info(get_name(), "=== Inicio test_fsm_basic ===", UVM_LOW)

    // 1. Esperar a que termine el reset inicial (tarea heredada de base_test)
    wait_reset();
    @(posedge env.dut_vif.clk);
    #1ns;

    // Checker 1: tras reset, la FSM debe estar en IDLE (todas las salidas a 0)
    reset_idle_chk: assert (env.dut_vif.adc_en  === 1'b0 &&
                            env.dut_vif.cic_en  === 1'b0 &&
                            env.dut_vif.cic_clr === 1'b0 &&
                            env.dut_vif.fir_en  === 1'b0)
      else `uvm_error(get_name(), "Fallo tras reset: se esperaban todas las salidas a 0")

    // 2. Transición IDLE -> ACTIVE (activamos conv_en = 1 durante 3 ciclos)
    seq = fsm_direct_seq::type_id::create("seq_active");
    seq.conv_en_val = 1'b1;
    seq.cycles_val  = 3;
    seq.start(env.m_fsm_agt.m_seqr);
    #1ns;

    // Checker 2: en ACTIVE se activan adc_en, cic_en y fir_en; cic_clr sigue a 0
    active_state_chk: assert (env.dut_vif.adc_en  === 1'b1 &&
                              env.dut_vif.cic_en  === 1'b1 &&
                              env.dut_vif.cic_clr === 1'b0 &&
                              env.dut_vif.fir_en  === 1'b1)
      else `uvm_error(get_name(), "Fallo en ACTIVE: adc_en, cic_en o fir_en no se activaron correctamente")

    // 3. Transición ACTIVE -> IDLE (bajamos conv_en = 0 durante 3 ciclos)
    seq = fsm_direct_seq::type_id::create("seq_idle");
    seq.conv_en_val = 1'b0;
    seq.cycles_val  = 3;
    seq.start(env.m_fsm_agt.m_seqr);
    #1ns;

    // Checker 3: al volver a IDLE todas las salidas deben volver a 0
    back_to_idle_chk: assert (env.dut_vif.adc_en  === 1'b0 &&
                              env.dut_vif.cic_en  === 1'b0 &&
                              env.dut_vif.cic_clr === 1'b0 &&
                              env.dut_vif.fir_en  === 1'b0)
      else `uvm_error(get_name(), "Fallo al volver a IDLE: las salidas no volvieron a 0")

    `uvm_info(get_name(), "=== Fin test_fsm_basic: todas las comprobaciones OK ===", UVM_LOW)
    phase.drop_objection(this);
  endtask : run_phase

endclass : test_fsm_basic
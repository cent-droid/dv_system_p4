class test_fsm_reset extends base_test;
  `uvm_component_utils(test_fsm_reset)

  rand int unsigned n_reset;    // duracion del reset en ciclos
  constraint c_n_reset { n_reset inside {[1:5]}; }

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  task run_phase(uvm_phase phase);
    fsm_direct_seq seq;

    phase.raise_objection(this);
    wait_reset();

    // val=1: reset en ACTIVE.  val=0: reset en IDLE
    for (int val = 1; val >= 0; val--) begin
      if (!this.randomize()) `uvm_fatal(get_name(), "Fallo en randomize()")
      seq = fsm_direct_seq::type_id::create("seq");
      seq.conv_en_val = val[0];
      seq.cycles_val  = 3;
      seq.start(env.m_fsm_agt.m_seqr);

      `uvm_info(get_name(), $sformatf("Reset de %0d ciclos con conv_en=%0d", n_reset, val), UVM_LOW)
      apply_reset(n_reset);

      // Al soltar el reset, la FSM vuelve a obedecer a conv_en
      repeat (2) @(posedge env.dut_vif.clk);
      #1ns;
      after_reset_chk: assert (env.dut_vif.adc_en === env.dut_vif.conv_en)
        else `uvm_error(get_name(), "La FSM no se recupera despues del reset")
    end

    phase.drop_objection(this);
  endtask : run_phase
endclass : test_fsm_reset
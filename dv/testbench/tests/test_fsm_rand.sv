class test_fsm_rand extends base_test;
  `uvm_component_utils(test_fsm_rand)

  // Configuracion aleatoria del escenario: cambia con cada semilla
  rand int unsigned n_trans;
  rand int unsigned max_cycles;
  constraint c_n_trans    { n_trans    inside {[20:50]}; }
  constraint c_max_cycles { max_cycles inside {[1:10]};  }

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  task run_phase(uvm_phase phase);
    fsm_rand_seq seq;

    phase.raise_objection(this);
    if (!this.randomize()) `uvm_fatal(get_name(), "Fallo en randomize()")
    wait_reset();

    seq = fsm_rand_seq::type_id::create("seq");
    seq.num_trans  = n_trans;
    seq.max_cycles = max_cycles;
    seq.start(env.m_fsm_agt.m_seqr);

    // Con conv_en ya estable, las salidas deben valer lo mismo que conv_en
    repeat (2) @(posedge env.dut_vif.clk);
    #1ns;
    rand_final_chk: assert ({env.dut_vif.adc_en, env.dut_vif.cic_en, env.dut_vif.fir_en}
                            === {3{env.dut_vif.conv_en}})
      else `uvm_error(get_name(), "Las salidas no siguen a conv_en")

    phase.drop_objection(this);
  endtask : run_phase
endclass : test_fsm_rand
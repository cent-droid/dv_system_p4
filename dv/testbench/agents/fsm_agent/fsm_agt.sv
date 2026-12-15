`ifndef _FSM_AGT
`define _FSM_AGT

`include "fsm_tr.sv"
`include "fsm_drv.sv"
`include "fsm_mon.sv"

class fsm_agt extends uvm_agent;
  `uvm_component_utils(fsm_agt)

  fsm_drv                driver;
  fsm_mon                monitor;
  uvm_sequencer #(fsm_tr) m_seqr;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    driver  = fsm_drv::type_id::create("driver", this);
    monitor = fsm_mon::type_id::create("monitor", this);
    m_seqr  = uvm_sequencer #(fsm_tr)::type_id::create("m_seqr", this);
  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    driver.seq_item_port.connect(m_seqr.seq_item_export);
  endfunction : connect_phase

endclass : fsm_agt

`endif // _FSM_AGT
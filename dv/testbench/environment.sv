//`include "agent_i2c.sv"
`include "fsm_agt.sv"

class environment extends uvm_env;  
  `uvm_component_utils(environment)
  
  //i2c_agent i2c_agt;
  //other agents
  fsm_agt m_fsm_agt;


  virtual dut_if dut_vif;
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
	
  function void build_phase(uvm_phase phase);
  //   i2c_agt = i2c_agent::type_id::create("i2c_agt", this);
	//Otros agentes creados
    super.build_phase(phase);
    m_fsm_agt = fsm_agt::type_id::create("m_fsm_agt", this);  


  endfunction

  function void connect_phase(uvm_phase phase);
    //interface from database  
    super.connect_phase(phase);
    if (!uvm_config_db#(virtual dut_if)::get(this, "", "dut_vif", dut_vif)) begin
      `uvm_fatal("ENV", "No se pudo obtener dut_vif de uvm_config_db")
    end

  endfunction
endclass : environment

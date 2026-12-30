`ifndef _FSM_TR
`define _FSM_TR

class fsm_tr extends uvm_sequence_item;
  // Campos de control (los usará el driver para estimular la FSM)
  rand bit          conv_en;
  rand int unsigned cycles;   // Cuántos ciclos de reloj mantener ese valor

  // Campos observados (los rellenará el monitor leyendo el DUT)
  bit reset_n;
  bit adc_en;
  bit cic_en;
  bit cic_clr;
  bit fir_en;

  // Limita los ciclos aleatorios para evitar esperas enormes en futuras secuencias
  constraint c_cycles_valid { cycles > 0; }

  // Registro en la fábrica de UVM (es un dato/objeto, por eso usa uvm_object_utils)
  `uvm_object_utils_begin(fsm_tr)
    `uvm_field_int(conv_en, UVM_ALL_ON)
    `uvm_field_int(cycles,  UVM_ALL_ON)
    `uvm_field_int(reset_n, UVM_ALL_ON)
    `uvm_field_int(adc_en,  UVM_ALL_ON)
    `uvm_field_int(cic_en,  UVM_ALL_ON)
    `uvm_field_int(cic_clr, UVM_ALL_ON)
    `uvm_field_int(fir_en,  UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "fsm_tr");
    super.new(name);
  endfunction : new

endclass : fsm_tr

`endif // _FSM_TR

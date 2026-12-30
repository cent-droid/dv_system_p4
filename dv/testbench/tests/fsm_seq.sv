`ifndef _FSM_SEQ
`define _FSM_SEQ

`include "fsm_tr.sv"

// ------------------------------------------------------------------
// 1. Secuencia dirigida: el test fija conv_en y los ciclos exactos
// ------------------------------------------------------------------
class fsm_direct_seq extends uvm_sequence #(fsm_tr);
  `uvm_object_utils(fsm_direct_seq)

  // Parámetros que configurará el testcase antes de lanzar la secuencia
  bit          conv_en_val = 1'b0;
  int unsigned cycles_val  = 2;

  function new(string name = "fsm_direct_seq");
    super.new(name);
  endfunction : new

  virtual task body();
    `uvm_info(get_type_name(), $sformatf("Transaccion dirigida: conv_en=%0b, cycles=%0d",
              conv_en_val, cycles_val), UVM_LOW)

    `uvm_do_with(req, {
      req.conv_en == conv_en_val;
      req.cycles  == cycles_val;
    })
  endtask : body
endclass : fsm_direct_seq

// ------------------------------------------------------------------
// 2. Secuencia aleatoria: num_trans transacciones de 1 a max_cycles ciclos
// ------------------------------------------------------------------
class fsm_rand_seq extends uvm_sequence #(fsm_tr);
  `uvm_object_utils(fsm_rand_seq)

  int unsigned num_trans = 5;
  int unsigned max_cycles = 10;


  function new(string name = "fsm_rand_seq");
    super.new(name);
  endfunction : new

  virtual task body();
    `uvm_info(get_type_name(), $sformatf("%0d transacciones aleatorias de 1 a %0d ciclos",
              num_trans, max_cycles), UVM_LOW)

    repeat (num_trans) begin
      // Restriccion del escenario: se aplica al randomizar cada transaccion
      `uvm_do_with(req, { req.cycles <= max_cycles; })
    end
  endtask : body
endclass : fsm_rand_seq

`endif // _FSM_SEQ
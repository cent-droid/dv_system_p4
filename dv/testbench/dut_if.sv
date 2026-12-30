`ifndef _DUT_IF
`define _DUT_IF

interface dut_if();
  logic clk;
  logic reset_n;   // activo a nivel bajo

  logic conv_en;
  logic adc_en;
  logic cic_en;
  logic cic_clr;
  logic fir_en;

  // ---------------- Assertions (SVA) ----------------
  // En reset, todas las salidas a 0
  reset_outputs_chk: assert property (@(posedge clk)
      !reset_n |=> {adc_en, cic_en, fir_en, cic_clr} == 4'b0000)
    else `uvm_error("DUT_IF", "Salidas distintas de 0 en reset")

  // conv_en=1 -> salidas activas en el ciclo siguiente
  to_active_chk: assert property (@(posedge clk) disable iff (!reset_n)
      conv_en |=> {adc_en, cic_en, fir_en} == 3'b111)
    else `uvm_error("DUT_IF", "No pasa a ACTIVE con conv_en=1")

  // conv_en=0 -> salidas inactivas en el ciclo siguiente
  to_idle_chk: assert property (@(posedge clk) disable iff (!reset_n)
      !conv_en |=> {adc_en, cic_en, fir_en} == 3'b000)
    else `uvm_error("DUT_IF", "No pasa a IDLE con conv_en=0")

  // ---------------- Cobertura funcional ----------------
  // adc_en=1 equivale a ACTIVE; adc_en=0, a IDLE
  covergroup cg_fsm @(posedge clk iff reset_n);
    cp_state: coverpoint adc_en {
      bins idle      = {0};
      bins active    = {1};
      bins to_active = (0 => 1);
      bins to_idle   = (1 => 0);
    }
    cp_conv_en: coverpoint conv_en {
      bins off     = {0};
      bins on      = {1};
      bins pulse_1 = (0 => 1 => 0);     // pulso de 1 solo ciclo
      bins long_on = (1 => 1 => 1 => 1);  // 4 o mas ciclos seguidos
    }
  endgroup

  // Estado en el que estaba la FSM al llegar el reset
  covergroup cg_reset @(negedge reset_n);
    cp_reset_state: coverpoint adc_en {
      bins in_idle   = {0};
      bins in_active = {1};
    }
  endgroup

  cg_fsm   cg_fsm_i   = new();
  cg_reset cg_reset_i = new();

endinterface

`endif // _DUT_IF
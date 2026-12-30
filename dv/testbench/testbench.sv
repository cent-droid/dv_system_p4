import uvm_pkg::*;
`include "uvm_macros.svh"

`include "dut_if.sv"
`include "lib_test.sv"

module top;
  dut_if dut_if();
  
  fsm dut(
    .clk(dut_if.clk), 
    .rst_n (dut_if.reset_n),
    .conv_en (dut_if.conv_en),
    .adc_en  (dut_if.adc_en),
    .cic_en  (dut_if.cic_en),
    .cic_clr (dut_if.cic_clr),
    .fir_en  (dut_if.fir_en)

  );

  // Reloj básico (periodo = 10 unidades de tiempo)
  initial dut_if.clk = 0;
  always #5ns dut_if.clk = ~dut_if.clk;
  
  initial begin
    $dumpfile("dump.vcd"); $dumpvars;
    $shm_open("waves.shm");
    $shm_probe("ASM");

    // Pulso de reset inicial sencillo (activo a nivel bajo)
    dut_if.conv_en = 0;
    #1ns;                 // asi el flanco de bajada de reset_n no cae en t=0
    dut_if.reset_n = 0;
    #20ns;
    dut_if.reset_n = 1;

  end
  
  initial begin
    //interface to database
    uvm_config_db#(virtual dut_if)::set(null, "*", "dut_vif", dut_if);
    run_test();
  end
    
endmodule : top


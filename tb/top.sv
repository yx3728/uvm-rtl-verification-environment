`timescale 1ns/1ps

module tb_top;
  import uvm_pkg::*;
  import fifo_pkg::*;
  `include "uvm_macros.svh"

  logic clk = 0;
  always #5 clk = ~clk;

  fifo_if #(32, 16) vif(clk);

  fifo #(.WIDTH(32), .DEPTH(16)) dut (
    .clk(clk),
    .rst_n(vif.rst_n),
    .push(vif.push),
    .pop(vif.pop),
    .wdata(vif.wdata),
    .rdata(vif.rdata),
    .full(vif.full),
    .empty(vif.empty),
    .count(vif.count)
  );

  initial begin
    vif.rst_n = 0;
    vif.push = 0;
    vif.pop = 0;
    vif.wdata = '0;
    repeat (5) @(posedge clk);
    vif.rst_n = 1;
  end

  initial begin
    uvm_config_db#(virtual fifo_if.drv)::set(null, "uvm_test_top.env.agent.drv", "vif", vif);
    uvm_config_db#(virtual fifo_if.mon)::set(null, "uvm_test_top.env.agent.mon", "vif", vif);
    run_test();
  end
endmodule


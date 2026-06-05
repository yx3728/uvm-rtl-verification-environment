interface fifo_if #(parameter int WIDTH = 32, parameter int DEPTH = 16) (input logic clk);
  localparam int ADDR_W = $clog2(DEPTH);

  logic             rst_n;
  logic             push;
  logic             pop;
  logic [WIDTH-1:0] wdata;
  logic [WIDTH-1:0] rdata;
  logic             full;
  logic             empty;
  logic [ADDR_W:0]  count;

  clocking drv_cb @(posedge clk);
    output push, pop, wdata;
    input  full, empty, rdata, count;
  endclocking

  clocking mon_cb @(posedge clk);
    input rst_n, push, pop, wdata, rdata, full, empty, count;
  endclocking

  modport drv (clocking drv_cb, input rst_n);
  modport mon (clocking mon_cb);

  property reset_clears_state;
    @(posedge clk) !rst_n |=> (count == 0 && empty && !full);
  endproperty

  property no_overflow_accept;
    @(posedge clk) disable iff (!rst_n) full && push && !pop |=> count == DEPTH;
  endproperty

  property no_underflow_accept;
    @(posedge clk) disable iff (!rst_n) empty && pop && !push |=> count == 0;
  endproperty

  a_reset_clears_state: assert property (reset_clears_state);
  a_no_overflow_accept: assert property (no_overflow_accept);
  a_no_underflow_accept: assert property (no_underflow_accept);
endinterface


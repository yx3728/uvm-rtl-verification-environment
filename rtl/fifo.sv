module fifo #(
  parameter int WIDTH = 32,
  parameter int DEPTH = 16,
  localparam int ADDR_W = $clog2(DEPTH)
) (
  input  logic             clk,
  input  logic             rst_n,
  input  logic             push,
  input  logic             pop,
  input  logic [WIDTH-1:0] wdata,
  output logic [WIDTH-1:0] rdata,
  output logic             full,
  output logic             empty,
  output logic [ADDR_W:0]  count
);
  logic [WIDTH-1:0] mem [DEPTH];
  logic [ADDR_W-1:0] wr_ptr;
  logic [ADDR_W-1:0] rd_ptr;

  assign full  = (count == DEPTH);
  assign empty = (count == 0);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
      count  <= '0;
      rdata  <= '0;
    end else begin
      unique case ({push && !full, pop && !empty})
        2'b10: begin
          mem[wr_ptr] <= wdata;
          wr_ptr <= wr_ptr + 1'b1;
          count <= count + 1'b1;
        end
        2'b01: begin
          rdata <= mem[rd_ptr];
          rd_ptr <= rd_ptr + 1'b1;
          count <= count - 1'b1;
        end
        2'b11: begin
          mem[wr_ptr] <= wdata;
          wr_ptr <= wr_ptr + 1'b1;
          rdata <= mem[rd_ptr];
          rd_ptr <= rd_ptr + 1'b1;
        end
        default: begin
          rdata <= rdata;
        end
      endcase
    end
  end
endmodule


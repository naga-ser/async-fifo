// -----------------------------------------------------------------------------
// fifo_mem : dual-port storage array
//
// Write port : synchronous, in the write clock domain.
// Read port  : asynchronous (combinational) read. rd_data always shows the
//              word at the current read address, so the oldest word is
//              visible as soon as the FIFO is not empty ("first-word
//              fall-through", FWFT).
//
// Why reading memory written in another clock domain is safe here:
// a word is written BEFORE the write pointer moves, and the read side only
// sees the new write pointer 2+ read clocks later (through the
// synchronizer). By then the data in the array has long been stable.
// -----------------------------------------------------------------------------
module fifo_mem #(
  parameter int DATA_WIDTH = 32,
  parameter int ADDR_WIDTH = 4
) (
  input  logic                  wr_clk,
  input  logic                  wr_clken,   // wr_en && !full
  input  logic [ADDR_WIDTH-1:0] wr_addr,
  input  logic [DATA_WIDTH-1:0] wr_data,
  input  logic [ADDR_WIDTH-1:0] rd_addr,
  output logic [DATA_WIDTH-1:0] rd_data
);

  localparam int DEPTH = 1 << ADDR_WIDTH;

  logic [DATA_WIDTH-1:0] mem [DEPTH];

  always_ff @(posedge wr_clk) begin
    if (wr_clken)
      mem[wr_addr] <= wr_data;
  end

  assign rd_data = mem[rd_addr];

endmodule

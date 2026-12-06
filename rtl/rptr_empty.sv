// -----------------------------------------------------------------------------
// rptr_empty : read pointer + EMPTY flag (read clock domain)
//
// Mirror image of wptr_full.
//
// EMPTY condition: the next read pointer equals the write pointer synced
// into the read domain (all bits, including the wrap bit, are equal).
//
// EMPTY resets to 1 (nothing stored yet).
//
// EMPTY is pessimistic: the write pointer it compares against is 2 rd_clk
// cycles old, so EMPTY may stay high briefly after a write. Safe: we never
// read a slot that has not been written.
// -----------------------------------------------------------------------------
module rptr_empty #(
  parameter int ADDR_WIDTH = 4
) (
  input  logic                  rd_clk,
  input  logic                  rd_rst_n,
  input  logic                  rd_en,
  input  logic [ADDR_WIDTH:0]   rq2_wr_gray,   // write ptr synced into rd_clk
  output logic                  empty,
  output logic [ADDR_WIDTH-1:0] rd_addr,
  output logic [ADDR_WIDTH:0]   rd_gray
);

  logic [ADDR_WIDTH:0] rd_bin, rd_bin_next, rd_gray_next;
  logic                empty_next;

  // Reads are ignored while empty (no underflow).
  assign rd_bin_next  = rd_bin + (ADDR_WIDTH+1)'(rd_en && !empty);
  assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;   // binary -> Gray

  assign rd_addr = rd_bin[ADDR_WIDTH-1:0];

  assign empty_next = (rd_gray_next == rq2_wr_gray);

  always_ff @(posedge rd_clk or negedge rd_rst_n) begin
    if (!rd_rst_n) begin
      rd_bin  <= '0;
      rd_gray <= '0;
      empty   <= 1'b1;
    end else begin
      rd_bin  <= rd_bin_next;
      rd_gray <= rd_gray_next;
      empty   <= empty_next;
    end
  end

endmodule

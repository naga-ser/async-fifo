// -----------------------------------------------------------------------------
// wptr_full : write pointer + FULL flag (write clock domain)
//
// Pointers are ADDR_WIDTH+1 bits wide. The low ADDR_WIDTH bits address the
// memory; the extra MSB is a "wrap" bit that flips every time the pointer
// goes around the buffer. That extra bit is what lets us tell FULL apart
// from EMPTY (both have equal addresses).
//
// Two versions of the pointer are kept:
//   wr_bin  : binary  -> easy to increment, used as the memory address
//   wr_gray : Gray    -> sent across to the read domain (1 bit changes/step)
//
// FULL condition, in Gray code:
//   the writer has lapped the reader by exactly one buffer, so
//   - the top two bits of wr_gray are the INVERSE of the synced read pointer's
//   - all remaining bits are equal
// (In binary it would just be "MSB differs, rest equal"; Gray code reflects
//  the second-from-top bit as well, hence two inverted bits.)
//
// FULL is computed from the NEXT pointer value and registered, so it is
// asserted on the same clock edge that writes the last free slot.
//
// FULL is pessimistic: the read pointer it compares against is 2 wr_clk
// cycles old, so FULL may stay high a little after a read frees a slot.
// That is safe (we never overwrite); it only costs a bit of throughput.
// -----------------------------------------------------------------------------
module wptr_full #(
  parameter int ADDR_WIDTH = 4
) (
  input  logic                  wr_clk,
  input  logic                  wr_rst_n,
  input  logic                  wr_en,
  input  logic [ADDR_WIDTH:0]   wq2_rd_gray,   // read ptr synced into wr_clk
  output logic                  full,
  output logic [ADDR_WIDTH-1:0] wr_addr,
  output logic [ADDR_WIDTH:0]   wr_gray
);

  logic [ADDR_WIDTH:0] wr_bin, wr_bin_next, wr_gray_next;
  logic                full_next;

  // Writes are ignored while full (protects the data already stored).
  assign wr_bin_next  = wr_bin + (ADDR_WIDTH+1)'(wr_en && !full);
  assign wr_gray_next = (wr_bin_next >> 1) ^ wr_bin_next;   // binary -> Gray

  assign wr_addr = wr_bin[ADDR_WIDTH-1:0];

  assign full_next = (wr_gray_next == {~wq2_rd_gray[ADDR_WIDTH:ADDR_WIDTH-1],
                                        wq2_rd_gray[ADDR_WIDTH-2:0]});

  always_ff @(posedge wr_clk or negedge wr_rst_n) begin
    if (!wr_rst_n) begin
      wr_bin  <= '0;
      wr_gray <= '0;
      full    <= 1'b0;
    end else begin
      wr_bin  <= wr_bin_next;
      wr_gray <= wr_gray_next;
      full    <= full_next;
    end
  end

endmodule

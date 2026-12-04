// -----------------------------------------------------------------------------
// sync_2ff : multi-bit two-flop synchronizer
//
// Moves a value from another clock domain into the 'clk' domain.
// The first flop (meta) can go metastable; the second flop (q) gives it a
// full clock period to settle before anyone uses it.
//
// NOTE: syncing a multi-bit bus like this is ONLY safe because the input is
// Gray-coded (exactly one bit changes per increment). With a binary bus,
// several bits could be caught mid-transition and q could show a value that
// never existed.
// -----------------------------------------------------------------------------
module sync_2ff #(
  parameter int WIDTH = 5
) (
  input  logic             clk,
  input  logic             rst_n,
  input  logic [WIDTH-1:0] d,
  output logic [WIDTH-1:0] q
);

  logic [WIDTH-1:0] meta;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      meta <= '0;
      q    <= '0;
    end else begin
      meta <= d;
      q    <= meta;
    end
  end

endmodule

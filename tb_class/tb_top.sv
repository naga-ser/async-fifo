// -----------------------------------------------------------------------------
// tb_top : top module for the class-based testbench
//
// Generates the two clocks, applies reset, instantiates the DUT and the
// interface, then hands the interface to the test.
//
// Clock periods (ns) can be changed from the command line, e.g.
//   vsim tb_top +WR_PERIOD=14 +RD_PERIOD=10
// so the same test runs with either side faster.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps

module tb_top;

  import fifo_pkg::*;

  logic    wr_clk = 0;
  logic    rd_clk = 0;
  realtime wr_half = 5.0;     // default: 10 ns write clock
  realtime rd_half = 7.0;     // default: 14 ns read clock

  fifo_if #(.DW(DW)) intf (.wr_clk(wr_clk), .rd_clk(rd_clk));

  async_fifo #(.DATA_WIDTH(DW), .ADDR_WIDTH(AW)) dut (
    .wr_clk   (wr_clk),
    .wr_rst_n (intf.wr_rst_n),
    .wr_en    (intf.wr_en),
    .wr_data  (intf.wr_data),
    .full     (intf.full),
    .rd_clk   (rd_clk),
    .rd_rst_n (intf.rd_rst_n),
    .rd_en    (intf.rd_en),
    .rd_data  (intf.rd_data),
    .empty    (intf.empty)
  );

  // ---------------------------------------------------------------- clocks
  initial begin
    int unsigned p;
    if ($value$plusargs("WR_PERIOD=%d", p)) wr_half = p / 2.0;
    if ($value$plusargs("RD_PERIOD=%d", p)) rd_half = p / 2.0;
    $display("Write clock period = %0.1f ns, read clock period = %0.1f ns",
             2 * wr_half, 2 * rd_half);
    fork
      forever #(wr_half) wr_clk = ~wr_clk;
      forever #(rd_half) rd_clk = ~rd_clk;
    join_none
  end

  // ------------------------------------------------------- reset + run test
  initial begin
    fifo_test    test;
    int unsigned errors;

    intf.wr_en    = 1'b0;
    intf.rd_en    = 1'b0;
    intf.wr_data  = '0;
    intf.wr_rst_n = 1'b0;
    intf.rd_rst_n = 1'b0;

    #50;
    @(negedge wr_clk) intf.wr_rst_n = 1'b1;
    @(negedge rd_clk) intf.rd_rst_n = 1'b1;

    test = new(intf);
    test.run(errors);
    $finish;
  end

  // Safety net in case the test hangs (e.g. a flag gets stuck).
  initial begin
    #5ms;
    $fatal(1, "Timeout: test did not finish");
  end

endmodule

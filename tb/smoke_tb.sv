// -----------------------------------------------------------------------------
// smoke_tb : directed smoke test for async_fifo
//
// Purpose: a quick "does it basically work" check before building a real
// testbench. Plain SystemVerilog, no classes.
//
// Checking approach: a queue acts as the reference model.
//   - push wr_data whenever the DUT actually accepts a write (wr_en && !full)
//   - pop and compare whenever the DUT actually completes a read
//     (rd_en && !empty)
// Because the model uses the same accept conditions as the DUT, ignored
// writes (while full) and ignored reads (while empty) are handled naturally.
//
// Tests:
//   1. Reset values      : empty = 1, full = 0
//   2. Fill              : 16 writes -> full asserts; a 17th write is ignored
//   3. Drain             : read everything back in order -> empty asserts;
//                          an extra read is ignored
//   4. Concurrent random : random writes and reads at the same time,
//                          then drain and check nothing was lost
//
// Clocks: write 100 MHz (10 ns), read ~71 MHz (14 ns), so the two domains
// drift against each other.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps

module smoke_tb;

  localparam int DW    = 32;
  localparam int AW    = 4;
  localparam int DEPTH = 1 << AW;

  logic          wr_clk = 0, rd_clk = 0;
  logic          wr_rst_n = 0, rd_rst_n = 0;
  logic          wr_en = 0, rd_en = 0;
  logic [DW-1:0] wr_data = '0;
  logic [DW-1:0] rd_data;
  logic          full, empty;

  logic [DW-1:0] model [$];   // reference model
  int            errors   = 0;
  int            n_writes = 0;
  int            n_reads  = 0;

  always #5 wr_clk = ~wr_clk;
  always #7 rd_clk = ~rd_clk;

  async_fifo #(.DATA_WIDTH(DW), .ADDR_WIDTH(AW)) dut (.*);

  // ---------------------------------------------------------------- scoreboard
  always @(posedge wr_clk) begin
    if (wr_rst_n && wr_en && !full) begin
      model.push_back(wr_data);
      n_writes++;
    end
  end

  always @(posedge rd_clk) begin
    if (rd_rst_n && rd_en && !empty) begin
      if (model.size() == 0) begin
        $error("[%0t] read completed but model is empty (underflow)", $time);
        errors++;
      end else begin
        logic [DW-1:0] exp;
        exp = model.pop_front();
        if (rd_data !== exp) begin
          $error("[%0t] data mismatch: got %h, expected %h", $time, rd_data, exp);
          errors++;
        end
      end
      n_reads++;
    end
  end

  // ------------------------------------------------------------------- helpers
  task automatic check(input bit cond, input string msg);
    if (!cond) begin
      $error("[%0t] CHECK FAILED: %s", $time, msg);
      errors++;
    end
  endtask

  // Read until empty. Waits first so the last write pointer can cross
  // into the read domain (2-flop synchronizer).
  task automatic drain();
    repeat (6) @(negedge rd_clk);
    rd_en = 1;
    do @(negedge rd_clk); while (!empty);
    rd_en = 0;
  endtask

  // --------------------------------------------------------------------- tests
  initial begin
    // ---- reset
    repeat (3) @(negedge wr_clk);
    wr_rst_n = 1;
    @(negedge rd_clk);
    rd_rst_n = 1;

    // ---- 1. reset values
    $display("[%0t] Test 1: reset values", $time);
    check(empty == 1, "empty should be 1 after reset");
    check(full  == 0, "full should be 0 after reset");

    // ---- 2. fill
    $display("[%0t] Test 2: fill to full", $time);
    for (int i = 0; i < DEPTH; i++) begin
      @(negedge wr_clk);
      wr_en   = 1;
      wr_data = 32'hA000_0000 + i;
    end
    @(negedge wr_clk);
    check(full == 1, "full should be 1 after 16 writes");
    wr_data = 32'hDEAD_BEEF;            // 17th write: must be ignored
    @(negedge wr_clk);
    wr_en = 0;
    check(full == 1, "full should stay 1 (no reads yet)");
    check(n_writes == DEPTH, "exactly 16 writes should have been accepted");

    // ---- 3. drain
    $display("[%0t] Test 3: drain to empty", $time);
    drain();
    check(empty == 1, "empty should be 1 after draining");
    check(model.size() == 0, "model should be empty after draining");
    @(negedge rd_clk);
    rd_en = 1;                          // read while empty: must be ignored
    @(negedge rd_clk);
    rd_en = 0;
    check(n_reads == DEPTH, "exactly 16 reads should have completed");

    // ---- 4. concurrent random traffic
    $display("[%0t] Test 4: concurrent random writes and reads", $time);
    fork
      repeat (300) begin
        @(negedge wr_clk);
        wr_en   = $urandom_range(0, 1);
        wr_data = $urandom;
      end
      repeat (300) begin
        @(negedge rd_clk);
        rd_en = $urandom_range(0, 1);
      end
    join
    @(negedge wr_clk);
    wr_en = 0;
    drain();
    check(model.size() == 0, "model should be empty after final drain");
    check(n_writes == n_reads, "every accepted write should have been read");

    // ---- result
    $display("--------------------------------------------------");
    $display("writes accepted = %0d, reads completed = %0d", n_writes, n_reads);
    if (errors == 0) $display("SMOKE TEST PASSED");
    else             $display("SMOKE TEST FAILED: %0d error(s)", errors);
    $display("--------------------------------------------------");
    $finish;
  end

  // Safety net in case something hangs (e.g. empty never asserts).
  initial begin
    #200us;
    $error("Timeout");
    $finish;
  end

endmodule

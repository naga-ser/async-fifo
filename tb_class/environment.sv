// -----------------------------------------------------------------------------
// environment : builds and connects all testbench components
//
//   wr_gen --mbx--> wr_drv ==> DUT write side --> wr_mon --mbx--+
//                                                               +--> scoreboard
//   rd_gen --mbx--> rd_drv ==> DUT read side  --> rd_mon --mbx--+
//
// The two sides are completely independent (separate clocks, separate
// components), just like the two ports of the real FIFO.
// -----------------------------------------------------------------------------
class environment;

  virtual fifo_if          vif;

  mailbox #(fifo_txn)      wr_gen2drv, rd_gen2drv;
  mailbox #(bit [DW-1:0])  wr_mon2sb,  rd_mon2sb;

  generator   wr_gen, rd_gen;
  wr_driver   wr_drv;
  rd_driver   rd_drv;
  wr_monitor  wr_mon;
  rd_monitor  rd_mon;
  scoreboard  sb;

  int unsigned n_check_errors = 0;

  function new(virtual fifo_if vif);
    this.vif   = vif;
    wr_gen2drv = new();
    rd_gen2drv = new();
    wr_mon2sb  = new();
    rd_mon2sb  = new();
    wr_gen     = new("wr_gen", wr_gen2drv);
    rd_gen     = new("rd_gen", rd_gen2drv);
    wr_drv     = new(vif, wr_gen2drv);
    rd_drv     = new(vif, rd_gen2drv);
    wr_mon     = new(vif, wr_mon2sb);
    rd_mon     = new(vif, rd_mon2sb);
    sb         = new(wr_mon2sb, rd_mon2sb);
  endfunction

  // Flags must come out of reset as empty = 1, full = 0.
  function void check_reset_values();
    if (vif.empty !== 1'b1) begin
      $error("[ENV] empty = %b after reset, expected 1", vif.empty);
      n_check_errors++;
    end
    if (vif.full !== 1'b0) begin
      $error("[ENV] full = %b after reset, expected 0", vif.full);
      n_check_errors++;
    end
  endfunction

  // Start the long-running components (they loop forever).
  task start();
    fork
      wr_drv.run();
      rd_drv.run();
      wr_mon.run();
      rd_mon.run();
      sb.run();
    join_none
  endtask

  // Run one phase and wait until every word it wrote has been read back.
  task run_phase(test_cfg cfg);
    int unsigned target;
    target = sb.n_reads + cfg.num_txns;
    $display("[%0t] Phase '%s': %0d txns, write delay %0d-%0d, read delay %0d-%0d",
             $time, cfg.name, cfg.num_txns,
             cfg.wr_min_delay, cfg.wr_max_delay, cfg.rd_min_delay, cfg.rd_max_delay);
    fork
      wr_gen.run(cfg.num_txns, cfg.wr_min_delay, cfg.wr_max_delay);
      rd_gen.run(cfg.num_txns, cfg.rd_min_delay, cfg.rd_max_delay);
    join
    wait (sb.n_reads >= target);
  endtask

  function int unsigned report();
    int unsigned total_errors;

    if (sb.model.size() != 0) begin
      $error("[ENV] %0d word(s) written but never read", sb.model.size());
      n_check_errors++;
    end
    if (sb.n_writes != sb.n_reads) begin
      $error("[ENV] writes (%0d) != reads (%0d)", sb.n_writes, sb.n_reads);
      n_check_errors++;
    end

    total_errors = sb.n_errors + n_check_errors;

    $display("==================================================");
    $display(" writes accepted            : %0d", sb.n_writes);
    $display(" reads completed            : %0d", sb.n_reads);
    $display(" max occupancy seen         : %0d / %0d", sb.max_occupancy, DEPTH);
    $display(" cycles full                : %0d", wr_mon.n_full_cycles);
    $display(" writes attempted while full: %0d", wr_mon.n_wr_while_full);
    $display(" cycles empty               : %0d", rd_mon.n_empty_cycles);
    $display(" reads attempted while empty: %0d", rd_mon.n_rd_while_empty);
    $display("--------------------------------------------------");
    if (total_errors == 0) $display(" TEST PASSED");
    else                   $display(" TEST FAILED: %0d error(s)", total_errors);
    $display("==================================================");
    return total_errors;
  endfunction

endclass

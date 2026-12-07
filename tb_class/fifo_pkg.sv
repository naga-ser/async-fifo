// -----------------------------------------------------------------------------
// fifo_pkg : all testbench classes, compiled together
//
// Order matters: a class must be defined before another class uses it.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps

package fifo_pkg;

  localparam int DW    = 32;
  localparam int AW    = 4;
  localparam int DEPTH = 1 << AW;

  `include "fifo_txn.sv"
  `include "test_cfg.sv"
  `include "generator.sv"
  `include "wr_driver.sv"
  `include "rd_driver.sv"
  `include "wr_monitor.sv"
  `include "rd_monitor.sv"
  `include "scoreboard.sv"
  `include "environment.sv"
  `include "fifo_test.sv"

endpackage

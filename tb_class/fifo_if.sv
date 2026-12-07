// -----------------------------------------------------------------------------
// fifo_if : interface between the class-based testbench and the DUT
//
// The FIFO has two independent sides, each on its own clock, so there is
// one pair of clocking blocks per clock domain:
//   *_drv_cb : used by a driver  (drives enables/data, samples the flag)
//   *_mon_cb : used by a monitor (samples only, never drives)
//
// Clocking block timing:
//   input  #1step : sample the value just BEFORE the clock edge, i.e. the
//                   value the DUT itself used at that edge.
//   output #1     : drive 1 ns AFTER the clock edge, so new values never
//                   race with the edge the DUT is sampling on.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps

interface fifo_if #(
  parameter int DW = 32
) (
  input logic wr_clk,
  input logic rd_clk
);

  logic          wr_rst_n, rd_rst_n;
  logic          wr_en,    rd_en;
  logic [DW-1:0] wr_data,  rd_data;
  logic          full,     empty;

  // ---------------- write domain
  clocking wr_drv_cb @(posedge wr_clk);
    default input #1step output #1;
    output wr_en, wr_data;
    input  full;
  endclocking

  clocking wr_mon_cb @(posedge wr_clk);
    default input #1step;
    input wr_rst_n, wr_en, wr_data, full;
  endclocking

  // ---------------- read domain
  clocking rd_drv_cb @(posedge rd_clk);
    default input #1step output #1;
    output rd_en;
    input  empty;
  endclocking

  clocking rd_mon_cb @(posedge rd_clk);
    default input #1step;
    input rd_rst_n, rd_en, rd_data, empty;
  endclocking

endinterface

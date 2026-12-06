// -----------------------------------------------------------------------------
// async_fifo : dual-clock asynchronous FIFO (top level)
//
// Default configuration: 32-bit data x 16 entries.
//
//            write clock domain          |          read clock domain
//                                        |
//   wr_en ->[ wptr_full ]--wr_gray-------+-->[ sync_2ff ]--rq2_wr_gray-->[ rptr_empty ]<- rd_en
//   full  <-[           ]<-wq2_rd_gray---+---[ sync_2ff ]<---rd_gray-----[            ]-> empty
//                 | wr_addr              |                                    | rd_addr
//                 v                      |                                    v
//   wr_data ->[ ================ fifo_mem (dual port) ================ ]-> rd_data
//
// Interface behaviour:
//   * Write: wr_data is stored on posedge wr_clk when wr_en && !full.
//   * Read : rd_data shows the oldest word whenever !empty (first-word
//            fall-through). Assert rd_en to pop it; the next word appears
//            after posedge rd_clk.
//   * wr_en while full and rd_en while empty are ignored (no overflow /
//     underflow).
//   * Each domain has its own active-low async reset. Both domains should
//     be reset together before use.
//
// Requires ADDR_WIDTH >= 2 (depth >= 4) because of the Gray-code full check.
// -----------------------------------------------------------------------------
module async_fifo #(
  parameter int DATA_WIDTH = 32,
  parameter int ADDR_WIDTH = 4      // depth = 2**ADDR_WIDTH = 16
) (
  // write domain
  input  logic                  wr_clk,
  input  logic                  wr_rst_n,
  input  logic                  wr_en,
  input  logic [DATA_WIDTH-1:0] wr_data,
  output logic                  full,

  // read domain
  input  logic                  rd_clk,
  input  logic                  rd_rst_n,
  input  logic                  rd_en,
  output logic [DATA_WIDTH-1:0] rd_data,
  output logic                  empty
);

  logic [ADDR_WIDTH-1:0] wr_addr, rd_addr;
  logic [ADDR_WIDTH:0]   wr_gray, rd_gray;          // Gray pointers
  logic [ADDR_WIDTH:0]   wq2_rd_gray, rq2_wr_gray;  // after synchronizers

  // read pointer -> write domain
  sync_2ff #(.WIDTH(ADDR_WIDTH+1)) u_sync_r2w (
    .clk   (wr_clk),
    .rst_n (wr_rst_n),
    .d     (rd_gray),
    .q     (wq2_rd_gray)
  );

  // write pointer -> read domain
  sync_2ff #(.WIDTH(ADDR_WIDTH+1)) u_sync_w2r (
    .clk   (rd_clk),
    .rst_n (rd_rst_n),
    .d     (wr_gray),
    .q     (rq2_wr_gray)
  );

  fifo_mem #(.DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)) u_mem (
    .wr_clk   (wr_clk),
    .wr_clken (wr_en && !full),
    .wr_addr  (wr_addr),
    .wr_data  (wr_data),
    .rd_addr  (rd_addr),
    .rd_data  (rd_data)
  );

  wptr_full #(.ADDR_WIDTH(ADDR_WIDTH)) u_wptr_full (
    .wr_clk      (wr_clk),
    .wr_rst_n    (wr_rst_n),
    .wr_en       (wr_en),
    .wq2_rd_gray (wq2_rd_gray),
    .full        (full),
    .wr_addr     (wr_addr),
    .wr_gray     (wr_gray)
  );

  rptr_empty #(.ADDR_WIDTH(ADDR_WIDTH)) u_rptr_empty (
    .rd_clk      (rd_clk),
    .rd_rst_n    (rd_rst_n),
    .rd_en       (rd_en),
    .rq2_wr_gray (rq2_wr_gray),
    .empty       (empty),
    .rd_addr     (rd_addr),
    .rd_gray     (rd_gray)
  );

endmodule

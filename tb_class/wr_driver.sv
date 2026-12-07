// -----------------------------------------------------------------------------
// wr_driver : drives the WRITE side of the FIFO (wr_clk domain)
//
// For each transaction:
//   1. stay idle for 'delay' write clocks
//   2. raise wr_en with the data
//   3. HOLD it until the DUT accepts it, i.e. until a clock edge where
//      full was low. While full, the DUT ignores the write, so holding
//      wr_en high also exercises "write attempted while full".
//
// Every transaction is eventually written, so N writes always produce N
// words for the read side; that is what lets a test phase end cleanly.
//
// All signal changes go through the clocking block, so they happen right
// after a clock edge and never race the DUT.
// -----------------------------------------------------------------------------
class wr_driver;

  virtual fifo_if      vif;
  mailbox #(fifo_txn)  mbx;     // from the generator

  function new(virtual fifo_if vif, mailbox #(fifo_txn) mbx);
    this.vif = vif;
    this.mbx = mbx;
  endfunction

  task run();
    fifo_txn t;

    // Line up with the clock before the first drive. Every drive below then
    // happens right after a clock edge. Without this, a transaction that is
    // already waiting at start-up gets driven between edges: the clocking
    // block defers that drive to the NEXT edge, but the handshake loop below
    // would treat that same edge as "accepted", counting a write the DUT
    // never saw (the word is lost and the test hangs).
    @(vif.wr_drv_cb);

    forever begin
      // If nothing is queued, block until there is, then line up with the
      // clock again before driving.
      if (!mbx.try_get(t)) begin
        mbx.get(t);
        @(vif.wr_drv_cb);
      end

      if (t.delay > 0) begin
        vif.wr_drv_cb.wr_en <= 1'b0;
        repeat (t.delay) @(vif.wr_drv_cb);
      end

      vif.wr_drv_cb.wr_en   <= 1'b1;
      vif.wr_drv_cb.wr_data <= t.data;

      // 'full' as sampled at an edge is the value the DUT used at that
      // edge: low means the write was accepted.
      do @(vif.wr_drv_cb); while (vif.wr_drv_cb.full);

      if (mbx.num() == 0)
        vif.wr_drv_cb.wr_en <= 1'b0;   // nothing left: go idle
    end
  endtask

endclass

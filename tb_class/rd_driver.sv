// -----------------------------------------------------------------------------
// rd_driver : drives the READ side of the FIFO (rd_clk domain)
//
// Mirror of wr_driver. For each transaction:
//   1. stay idle for 'delay' read clocks
//   2. raise rd_en
//   3. HOLD it until a clock edge where empty was low (a read completed).
//      While empty, the DUT ignores the read, so this also exercises
//      "read attempted while empty".
//
// The driver does not check data; that is the monitor + scoreboard's job.
// -----------------------------------------------------------------------------
class rd_driver;

  virtual fifo_if      vif;
  mailbox #(fifo_txn)  mbx;     // from the generator

  function new(virtual fifo_if vif, mailbox #(fifo_txn) mbx);
    this.vif = vif;
    this.mbx = mbx;
  endfunction

  task run();
    fifo_txn t;

    // Line up with the clock before the first drive (see wr_driver.sv for
    // why: a drive issued between edges is deferred to the next edge, which
    // would break the handshake loop's accept check).
    @(vif.rd_drv_cb);

    forever begin
      if (!mbx.try_get(t)) begin
        mbx.get(t);
        @(vif.rd_drv_cb);
      end

      if (t.delay > 0) begin
        vif.rd_drv_cb.rd_en <= 1'b0;
        repeat (t.delay) @(vif.rd_drv_cb);
      end

      vif.rd_drv_cb.rd_en <= 1'b1;

      do @(vif.rd_drv_cb); while (vif.rd_drv_cb.empty);

      if (mbx.num() == 0)
        vif.rd_drv_cb.rd_en <= 1'b0;
    end
  endtask

endclass

// -----------------------------------------------------------------------------
// rd_monitor : watches the READ side and reports completed reads
//
// Passive: it only samples. On every read clock edge:
//   rd_en && !empty -> a word was really read. Because the FIFO is
//                      first-word fall-through, rd_data sampled at this
//                      edge IS the word being popped: send it to the
//                      scoreboard.
//   rd_en &&  empty -> read attempted while empty (ignored): count
// -----------------------------------------------------------------------------
class rd_monitor;

  virtual fifo_if             vif;
  mailbox #(bit [DW-1:0])     mbx;     // to the scoreboard

  int unsigned n_empty_cycles    = 0;
  int unsigned n_rd_while_empty  = 0;

  function new(virtual fifo_if vif, mailbox #(bit [DW-1:0]) mbx);
    this.vif = vif;
    this.mbx = mbx;
  endfunction

  task run();
    forever begin
      @(vif.rd_mon_cb);
      if (!vif.rd_mon_cb.rd_rst_n) continue;

      if (vif.rd_mon_cb.empty)
        n_empty_cycles++;

      if (vif.rd_mon_cb.rd_en) begin
        if (vif.rd_mon_cb.empty) n_rd_while_empty++;
        else                     mbx.put(vif.rd_mon_cb.rd_data);
      end
    end
  endtask

endclass

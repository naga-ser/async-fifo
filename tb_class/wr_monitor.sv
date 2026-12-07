// -----------------------------------------------------------------------------
// wr_monitor : watches the WRITE side and reports accepted writes
//
// Passive: it only samples. On every write clock edge:
//   wr_en && !full -> a word was really written: send it to the scoreboard
//   wr_en &&  full -> write attempted while full (ignored by the DUT): count
//
// It also counts cycles spent full, so the report shows whether the test
// actually reached the full condition (a first step toward coverage).
// -----------------------------------------------------------------------------
class wr_monitor;

  virtual fifo_if             vif;
  mailbox #(bit [DW-1:0])     mbx;     // to the scoreboard

  int unsigned n_full_cycles    = 0;
  int unsigned n_wr_while_full  = 0;

  function new(virtual fifo_if vif, mailbox #(bit [DW-1:0]) mbx);
    this.vif = vif;
    this.mbx = mbx;
  endfunction

  task run();
    forever begin
      @(vif.wr_mon_cb);
      if (!vif.wr_mon_cb.wr_rst_n) continue;

      if (vif.wr_mon_cb.full)
        n_full_cycles++;

      if (vif.wr_mon_cb.wr_en) begin
        if (vif.wr_mon_cb.full) n_wr_while_full++;
        else                    mbx.put(vif.wr_mon_cb.wr_data);
      end
    end
  endtask

endclass

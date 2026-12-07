// -----------------------------------------------------------------------------
// scoreboard : reference model and checker
//
// The reference model is a queue: a FIFO's expected behaviour is exactly
// "what goes in first comes out first".
//   write seen -> push the word
//   read  seen -> pop the oldest word and compare with what the DUT gave
//
// Checks:
//   data mismatch : DUT returned the wrong word (or out of order)
//   underflow     : DUT completed a read with nothing stored
//   overflow      : more than DEPTH words stored at once, i.e. the DUT
//                   accepted a write it should have refused
// -----------------------------------------------------------------------------
class scoreboard;

  mailbox #(bit [DW-1:0]) wr_mbx;   // from wr_monitor
  mailbox #(bit [DW-1:0]) rd_mbx;   // from rd_monitor

  bit [DW-1:0] model [$];

  int unsigned n_writes      = 0;
  int unsigned n_reads       = 0;
  int unsigned n_errors      = 0;
  int unsigned max_occupancy = 0;

  function new(mailbox #(bit [DW-1:0]) wr_mbx, mailbox #(bit [DW-1:0]) rd_mbx);
    this.wr_mbx = wr_mbx;
    this.rd_mbx = rd_mbx;
  endfunction

  task run();
    fork
      forever begin
        bit [DW-1:0] d;
        wr_mbx.get(d);
        model.push_back(d);
        n_writes++;
        if (model.size() > max_occupancy) max_occupancy = model.size();
        if (model.size() > DEPTH) begin
          $error("[SB] overflow: %0d words stored, FIFO depth is %0d", model.size(), DEPTH);
          n_errors++;
        end
      end

      forever begin
        bit [DW-1:0] got, exp;
        rd_mbx.get(got);
        n_reads++;
        if (model.size() == 0) begin
          $error("[SB] underflow: read returned %h but nothing was written", got);
          n_errors++;
        end else begin
          exp = model.pop_front();
          if (got !== exp) begin
            $error("[SB] mismatch on read #%0d: got %h, expected %h", n_reads, got, exp);
            n_errors++;
          end
        end
      end
    join
  endtask

endclass

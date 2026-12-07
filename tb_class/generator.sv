// -----------------------------------------------------------------------------
// generator : creates randomized transactions and sends them to a driver
//
// One class serves both sides; the environment builds one instance for
// writes and one for reads, each connected to its own driver's mailbox.
// -----------------------------------------------------------------------------
class generator;

  string               name;
  mailbox #(fifo_txn)  mbx;     // to the driver

  function new(string name, mailbox #(fifo_txn) mbx);
    this.name = name;
    this.mbx  = mbx;
  endfunction

  task run(int unsigned n, int unsigned min_delay, int unsigned max_delay);
    fifo_txn t;
    repeat (n) begin
      t = new();
      t.min_delay = min_delay;
      t.max_delay = max_delay;
      if (!t.randomize())
        $fatal(1, "%s: randomize() failed", name);
      mbx.put(t);
    end
  endtask

endclass

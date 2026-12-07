// -----------------------------------------------------------------------------
// test_cfg : settings for one test phase
//
// A phase sends 'num_txns' writes and 'num_txns' reads. The delay ranges
// decide which side is faster:
//   writes fast, reads slow -> FIFO fills up -> full is exercised
//   writes slow, reads fast -> FIFO runs dry -> empty is exercised
// -----------------------------------------------------------------------------
class test_cfg;

  string       name;
  int unsigned num_txns;
  int unsigned wr_min_delay, wr_max_delay;
  int unsigned rd_min_delay, rd_max_delay;

  function new(string       name,
               int unsigned num_txns,
               int unsigned wr_min_delay, int unsigned wr_max_delay,
               int unsigned rd_min_delay, int unsigned rd_max_delay);
    this.name         = name;
    this.num_txns     = num_txns;
    this.wr_min_delay = wr_min_delay;
    this.wr_max_delay = wr_max_delay;
    this.rd_min_delay = rd_min_delay;
    this.rd_max_delay = rd_max_delay;
  endfunction

endclass

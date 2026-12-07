// -----------------------------------------------------------------------------
// fifo_test : the test itself, a list of traffic phases
//
// Each phase changes how fast each side runs, to push the FIFO into a
// different regime:
//   balanced     : both sides similar        -> FIFO hovers in the middle
//   write_heavy  : writes fast, reads slow   -> fills up, full exercised
//   read_heavy   : writes slow, reads fast   -> runs dry, empty exercised
//   back_to_back : both at full speed        -> max throughput, both flags
// -----------------------------------------------------------------------------
class fifo_test;

  environment  env;
  test_cfg     phases [$];

  function new(virtual fifo_if vif);
    env = new(vif);
    //         name            txns  wr_delay  rd_delay
    add_phase("balanced",      200,  0, 3,     0, 3);
    add_phase("write_heavy",   200,  0, 0,     2, 6);
    add_phase("read_heavy",    200,  2, 6,     0, 0);
    add_phase("back_to_back",  200,  0, 0,     0, 0);
  endfunction

  function void add_phase(string name, int unsigned n,
                          int unsigned wmin, int unsigned wmax,
                          int unsigned rmin, int unsigned rmax);
    test_cfg c;
    c = new(name, n, wmin, wmax, rmin, rmax);
    phases.push_back(c);
  endfunction

  task run(output int unsigned errors);
    env.check_reset_values();
    env.start();
    foreach (phases[i])
      env.run_phase(phases[i]);
    errors = env.report();
  endtask

endclass

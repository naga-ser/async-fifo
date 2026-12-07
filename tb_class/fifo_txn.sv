// -----------------------------------------------------------------------------
// fifo_txn : one FIFO operation
//
// Used for both sides:
//   write side : 'data' is written after 'delay' idle write clocks
//   read side  : 'data' is unused; one word is read after 'delay' idle
//                read clocks
//
// 'delay' controls traffic intensity. The generator sets min/max_delay
// before randomizing, so each test phase can make one side faster than the
// other (that is how full and empty get exercised).
// -----------------------------------------------------------------------------
class fifo_txn;

  rand bit [DW-1:0]   data;
  rand int unsigned   delay;     // idle cycles before this operation

  int unsigned        min_delay = 0;
  int unsigned        max_delay = 3;

  constraint c_delay { delay inside {[min_delay:max_delay]}; }

  function string convert2string();
    return $sformatf("data=%h delay=%0d", data, delay);
  endfunction

endclass

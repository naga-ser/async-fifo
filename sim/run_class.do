# Questa / ModelSim script for the class-based testbench.
# Run from the sim/ directory:
#   vsim -c -do run_class.do
#
# Runs the same test twice with a new random seed each time:
#   run 1: write clock faster than read clock
#   run 2: read clock faster than write clock
# Each run prints its seed ("Sv_Seed = ..."); to repeat a failing run,
# replace "random" with that number.

vlib work
vlog -sv ../rtl/sync_2ff.sv \
         ../rtl/fifo_mem.sv \
         ../rtl/wptr_full.sv \
         ../rtl/rptr_empty.sv \
         ../rtl/async_fifo.sv
vlog -sv +incdir+../tb_class \
         ../tb_class/fifo_if.sv \
         ../tb_class/fifo_pkg.sv \
         ../tb_class/tb_top.sv

vsim -onfinish stop -sv_seed random work.tb_top +WR_PERIOD=10 +RD_PERIOD=14
run -all
quit -sim

vsim -onfinish stop -sv_seed random work.tb_top +WR_PERIOD=14 +RD_PERIOD=10
run -all
quit -sim

quit -f

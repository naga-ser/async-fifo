# Questa / ModelSim script for the smoke test.
# Run from the sim/ directory:
#   vsim -c -do run_smoke.do
# (drop -c to open the GUI with waveforms)

vlib work
vlog -sv ../rtl/sync_2ff.sv \
         ../rtl/fifo_mem.sv \
         ../rtl/wptr_full.sv \
         ../rtl/rptr_empty.sv \
         ../rtl/async_fifo.sv \
         ../tb/smoke_tb.sv
vsim -voptargs=+acc work.smoke_tb
run -all
quit -f

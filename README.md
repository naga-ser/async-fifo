# Asynchronous FIFO — Design and Verification

A parameterized dual-clock asynchronous FIFO in SystemVerilog, verified step by
step: directed smoke test → class-based testbench → assertions and coverage →
full UVM testbench.

Default configuration: **32-bit data × 16 entries**.

> **Status:** work in progress. The project is built in versioned stages; see
> the roadmap below. Every design and testbench change is tracked in git, and
> the reasoning behind each change is recorded in `docs/decisions.md`.

## Design overview

- Separate write and read clock domains
- Gray-coded read/write pointers with an extra wrap bit (to tell full from empty)
- Two-flop synchronizers for pointer clock-domain crossing
- Registered, pessimistic `full` / `empty` flags (no overflow or underflow)
- First-word fall-through read

## Roadmap

| Version | Milestone | Status |
|---|---|---|
| v0.1 | RTL + directed smoke test | in progress |
| v0.2 | Class-based SystemVerilog testbench | planned |
| v0.3 | SVA assertions, functional and code coverage | planned |
| v0.4 | Fixes driven by coverage and testbench findings | planned |
| v1.0 | UVM testbench | planned |
| v1.1 | Coverage closure and regression | planned |

## Repository layout (planned)

```
rtl/        synthesizable design
tb/         directed and class-based testbenches
tb_uvm/     UVM testbench
docs/       design notes and decision log
sim/        simulator scripts
```

## Tools

- Questa (Intel FPGA Starter Edition)

## Reference

C. E. Cummings, "Simulation and Synthesis Techniques for Asynchronous FIFO
Design," SNUG San Jose, 2002.

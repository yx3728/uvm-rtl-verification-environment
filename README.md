# UVM-Based RTL Verification Environment

Reusable verification environment for a parameterized synchronous FIFO/peripheral-style RTL block. The project demonstrates verification planning, UVM component architecture, SystemVerilog Assertions, functional coverage, and Python/Makefile driven regressions.

## Highlights

- Verification plan covering reset, ordering, overflow, underflow, backpressure, and corner-case fill levels
- Parameterized FIFO RTL used as the design under test
- UVM testbench with sequence item, sequencer, driver, monitor, scoreboard, agent, environment, and randomized tests
- Interface-level SVA for reset behavior, illegal push/pop conditions, and protocol stability
- Coverage model for transaction types, depth bins, overflow/underflow attempts, and reset crossing
- Python regression launcher for directed and constrained-random test lists

## Project Layout

```text
.
├── rtl/fifo.sv
├── tb/fifo_if.sv
├── tb/fifo_pkg.sv
├── tb/top.sv
├── tests/testlist.yaml
├── scripts/run_regression.py
├── verif/verification_plan.md
└── Makefile
```

## Quick Start

Dry-run the regression commands:

```bash
python scripts/run_regression.py --dry-run
```

Run with your simulator by setting `SIM` and ensuring UVM is available:

```bash
make regress SIM=questa
make test TEST=fifo_reset_test SEED=42
```

The Makefile is simulator-neutral by design. It emits a clear error for unknown simulators so it can be adapted to Questa, VCS, Xcelium, or Verilator-based flows.

## Verification Scope

The environment verifies transaction-level FIFO behavior under constrained-random stimulus:

- Reset clears pointers, count, flags, and observed data state
- Push/pop ordering is preserved across randomized bursts
- Full and empty flags track fill-level boundaries
- Overflow and underflow attempts are detected and covered
- Directed tests target reset during activity and back-to-back operations


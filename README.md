# Asynchronous FIFO in Verilog

Dual-clock FIFO (default 8 bits x 16 words).

## Design
- Separate write and read clocks, with active-low asynchronous resets
- Gray-coded pointers cross between clock domains
- Two-flip-flop synchronisers
- Registered full and empty flags
- Read data is valid after the read clock edge that accepts the read

## Files
- rtl/async_fifo.v: design
- testbench/tb_async_fifo.v: self-checking testbench

## Verification
Random reads and writes with 10 ns and 14 ns clock periods.
Every accepted read is checked against the written data.
Simulator: Icarus Verilog on EDA Playground.

## Limits
Simulation does not model metastability. Both resets must be applied
together. No assertions, coverage, CDC tool checks or timing
constraints yet.

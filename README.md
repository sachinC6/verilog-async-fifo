# Asynchronous FIFO in Verilog

A dual-clock FIFO that safely passes data between two unrelated clock
domains. Default size: 8 bits x 16 words.

## Architecture

```
 write clock domain                       read clock domain

 wr_data --> [          dual-port memory          ] --> rd_data

 write pointer --Gray--> [2-FF sync] --> empty logic
 full logic    <-- [2-FF sync] <--Gray-- read pointer
```

## Parameters
| Name   | Default | Meaning            |
|--------|---------|--------------------|
| DATA_W | 8       | Data width in bits |
| ADDR_W | 4       | Depth is 2^ADDR_W (use 2 or more) |

## Ports
| Port    | Direction | Clock | Description |
|---------|-----------|-------|-------------|
| wclk    | input     | -     | Write clock |
| wrst_n  | input     | wclk  | Write reset, active low |
| wr_en   | input     | wclk  | Write request |
| wr_data | input     | wclk  | Data to write |
| full    | output    | wclk  | FIFO is full |
| rclk    | input     | -     | Read clock |
| rrst_n  | input     | rclk  | Read reset, active low |
| rd_en   | input     | rclk  | Read request |
| rd_data | output    | rclk  | Data read |
| empty   | output    | rclk  | FIFO is empty |

## Design Notes
- Pointers have one extra bit to tell full from empty
- Gray code changes one bit per step, so pointers can cross domains
- Two-flip-flop synchronisers reduce the risk of metastability
- `full` and `empty` are registered and may clear a few cycles late
- Writes when full and reads when empty are ignored

## Files
- `rtl/async_fifo.v`: design
- `testbench/tb_async_fifo.v`: self-checking testbench

## Quick start
```bash
git clone https://github.com/sachinC6/verilog-async-fifo.git
cd verilog-async-fifo
iverilog -g2012 -o sim.out rtl/async_fifo.v testbench/tb_async_fifo.v
vvp sim.out
```
You can also paste both files into EDA Playground, select Icarus Verilog and click Run.

## Verification
The testbench applies random reads and writes with 10 ns and 14 ns
clock periods, and checks every accepted read against the written data.

## Waveform
![Async FIFO waveform](docs/waveform.png)

## Limitations
- Simulation does not model metastability
- Both resets must be applied together
- No assertions, coverage, CDC tool checks or timing constraints yet

## Author
Sachin Chandra ([sachinC6](https://github.com/sachinC6))

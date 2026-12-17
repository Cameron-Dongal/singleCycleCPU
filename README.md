# 16-Bit Single-Cycle CPU
A 16-bit single-cycle CPU written in Verilog (inspired by [nand2tetris](https://www.nand2tetris.org/) and MHRD), verified in Icarus Verilog and deployed on a Digilent Nexys A7-100T FPGA using Yosys and openXC7 (`nextpnr-xilinx`).
## Live FPGA Demo
[![Nexys A7-100T FPGA Demo](https://img.youtube.com/vi/9MDrEow-a18/0.jpg)](https://www.youtube.com/watch?v=9MDrEow-a18)
### How the Demo Works
The board wrapper ([fpga_top.v](fpga/fpga_top.v)) connects the CPU to the Nexys A7-100T's switches, LEDs, and 7-segment displays using memory-mapped I/O:
- **Clock Divider:** Divides the 100 MHz board clock down to ~11.92 Hz (`cpu_clk`) so each update is visible, while the 7-segment scanner ([Design_code.v](fpga/seven_seg/Design_code.v)) runs at the full 100 MHz to avoid flicker.
- **MMIO Input (`0x001E`):** Reading address `30` (`16'h001E`) returns the live 16-bit slide switches (`sw[15:0]`) instead of Data RAM.
- **MMIO Output (`0x001F`):** Writing to address `31` (`16'h001F`) latches `result` onto `led[15:0]` (binary) and the right 4-digit 7-segment display (decimal), while the left 4-digit display shows `sw` (decimal).
- **Program ([program.hex](fpga/program.hex)):** A 13-instruction loop reads `RAM[0]`, adds `sw`, saves the new sum back to `RAM[0]`, writes it to `0x001F`, and jumps back to the start (`btnc` resets `PC` and `led` to `0`).
---
## Architecture
- **Datapath (`cpu.v`):** 16-bit Address Register (`AR`), Main/Data Register (`MR`), and Program Counter (`PC`) built structurally from D flip-flops, half/full adders, and multiplexers.
- **ALU (`alu16bit.v`):** 16 arithmetic and logical operations ([opcode_table.md](opcode_table.md)), performing 2's complement subtraction without a dedicated subtractor via carry-in negation (`A + ~B + 1`) and double inversion (`~(~A + B)`).
- **Decoder (`decoder.v`):** Translates 16-bit instructions (`cToM`, `dst`, `op1`, `op2`, `opcode`, `JifZ`, and dual-mode 5-bit ALU immediate / 15-bit constant load).
- **Memory (`top.v`, `ram.v`):** Separate 256-word instruction ROM and data RAM with combinational reads and clocked writes.

| 16-Bit ALU (`alu16bit.v`) | CPU Core (`cpu.v`) |
| :---: | :---: |
| ![16-bit ALU](fpga/diagrams/alu16bit.svg) | ![CPU Core](fpga/diagrams/cpu.svg) |

---
## Verification & FPGA Results
### Simulation (`iverilog` / `vvp`)
- `alu16bit_tb.v`: **628 tests, 0 failures** (edge cases + randomized inputs across all 16 opcodes).
- `top_tb.v`: **PASS in 50 cycles** (21-instruction loop computing `sum = 3 + 2 + 1 = 6` in `RAM[1]`).
### Synthesis & Place-and-Route (`xc7a100tcsg324-1`)
Synthesized with Yosys `0.71` (`-nobram` Distributed LUTRAM) and placed/routed with `nextpnr-xilinx`:
| Metric | `fpga_top` (`sw` + `led` + Dual 7-Seg) |
| :--- | :---: |
| **CPU $f_{\max}$** | **65.95 MHz** *(runs at ~11.92 Hz in demo)* |
| **100 MHz Display Clock $f_{\max}$** | **420.70 MHz** |
| **Slice LUTs** | **1,164** (1%) *(~800 LUTs from 7-seg `/ 10` & `% 10` dividers)* |
| **Flip-Flops** | **109** (<1%) |
| **Carry Chains (`CARRY4`)** | **107** (<1%) |
| **I/O Pins** | **50** (23%) |

---
## How to Run
### Run Simulation
*(Tests raw ISA execution on `top.v` only, not the `fpga_top.v` board.)*
```bash
iverilog -Wall -o top_tb.out singleCycleCPU.srcs/sim_1/new/top_tb.v singleCycleCPU.srcs/sources_1/new/*.v
vvp top_tb.out
```
### Flash to Nexys A7-100T
```bash
openFPGALoader -b nexys_a7_100 fpga/fpga_top.bit
```
- `sw[15:0]` sets the step size (shown in decimal on the left 4-digit display).
- `led[15:0]` (binary) and the right 4-digit display (decimal) count up by `sw` (`sw = 0` pauses; `btnc` resets).
---
## Acknowledgments
- Architecture inspired by [nand2tetris](https://www.nand2tetris.org/) and MHRD.
- 7-segment display driver in `fpga/seven_seg/` adapted from [Avinashabroy/Seven_Segment_Display_FPGA_Project](https://github.com/Avinashabroy/Seven_Segment_Display_FPGA_Project) (MIT License).

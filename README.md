# 16-Bit Single-Cycle CPU
A 16-bit single-cycle CPU written in Verilog (inspired by [nand2tetris](https://www.nand2tetris.org/) and MHRD), verified in Icarus Verilog and deployed on a Digilent Nexys A7-100T FPGA using Yosys and openXC7 (`nextpnr-xilinx`).
## Live FPGA Demo
[![Nexys A7-100T FPGA Demo](https://img.youtube.com/vi/9MDrEow-a18/0.jpg)](https://www.youtube.com/watch?v=9MDrEow-a18)
### How the Demo Works
The board wrapper ([fpga_top.v](fpga/fpga_top.v)) connects the CPU to the Nexys A7-100T's switches, LEDs, and 7-segment displays using memory-mapped I/O:
- **Clock Divider:** Divides the 100 MHz board clock down to ~11.92 Hz (`cpu_clk`) so each update is visible, while the 7-segment scanner ([Design_code.v](fpga/seven_seg/Design_code.v)) runs at the full 100 MHz to avoid flicker.
- **MMIO Input (`0x001E`):** Reading address `30` (`16'h001E`) returns the live 16-bit slide switches (`sw[15:0]`) instead of Data RAM.
- **MMIO Output (`0x001F`):** Writing to address `31` (`16'h001F`) latches `result` onto `led[15:0]` (full 16-bit binary) and the right 4-digit 7-segment display (lowest 4 decimal digits, `0000`–`9999`), while the left 4-digit display shows `sw` (`0000`–`9999`).
- **Program ([program.hex](fpga/program.hex)):** A 13-instruction program (3 initialization instructions followed by a 10-instruction loop from `PC = 3` to `12`) reads `RAM[0]`, adds `sw`, saves the new sum back to `RAM[0]`, writes it to `0x001F`, and jumps back to `3` (`btnc` resets `PC` and `led` to `0`).
---
## Architecture
- **Datapath (`cpu.v`):** 16-bit Address Register (`AR`), Main/Data Register (`MR`), and Program Counter (`PC`) built structurally from D flip-flops, half/full adders, and multiplexers.
- **ALU (`alu16bit.v`):** 16 arithmetic and logical operations ([opcode_table.md](opcode_table.md)), performing 2's complement subtraction without a dedicated subtractor via carry-in negation (`A + ~B + 1`) and double inversion (`~(~A + B)`).
- **Decoder (`decoder.v`):** Translates 16-bit instructions (`cToM`, `dst`, `op1`, `op2`, `opcode`, `JifZ`, and dual-mode 5-bit ALU immediate / 15-bit constant load).
- **Memory (`top.v`, `ram.v`):** Separate 256-word instruction ROM and data RAM with combinational reads and clocked writes.

<<<<<<< HEAD
### FPGA Top-Level (`fpga_top.v`)
![FPGA Top-Level](fpga/diagrams/fpga_top.svg)

### CPU Core (`cpu.v`)
![CPU Core](fpga/diagrams/cpu.svg)

### 16-Bit ALU (`alu16bit.v`)
![16-bit ALU](fpga/diagrams/alu16bit.svg)

*(Additional module schematics for `decoder.v` and `top.v` are in [fpga/diagrams/](fpga/diagrams/).)*
=======
### 16-Bit ALU (`alu16bit.v`)
![16-bit ALU](fpga/diagrams/alu16bit.svg)
### CPU Core (`cpu.v`)
![CPU Core](fpga/diagrams/cpu.svg)
>>>>>>> ff1c601f1dc17640bf5a740f088c79eb6902cbe4

---
## Verification & FPGA Results
### Simulation (`iverilog` / `vvp`)
- `alu16bit_tb.v`: **628 tests, 0 failures** (edge cases + randomized inputs across all 16 opcodes).
- `top_tb.v`: **PASS in 50 cycles** (21-instruction loop computing `sum = 3 + 2 + 1 = 6` in `RAM[1]`).
### Synthesis & Place-and-Route (`xc7a100tcsg324-1`)
Synthesized `fpga_top.v` with Yosys `0.71` (`-nobram` Distributed LUTRAM) and placed/routed with `nextpnr-xilinx`:

| Metric | `fpga_top` (`sw` + `led` + Dual 7-Seg) |
| :--- | :---: |
| **`nextpnr` Estimated $f_{\max}$ (`cpu_clk`)** | **65.95 MHz** *(fabric-divided clock, timed at default 100 MHz constraint; runs at ~11.92 Hz in demo)* |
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
### Build & Flash to Nexys A7-100T
From `fpga/` (with `/opt/openxc7/export.sh` sourced and `chipdb-xc7a100tcsg324-1.bin` generated):
```bash
yosys -p "read_verilog ../singleCycleCPU.srcs/sources_1/new/*.v seven_seg/Design_code.v fpga_top.v; synth_xilinx -flatten -abc9 -nobram -arch xc7 -top fpga_top; write_json fpga_top.json"
nextpnr-xilinx --chipdb /opt/openxc7/share/nextpnr/chipdb-xc7a100tcsg324-1.bin --xdc nexys-a7-100t.xdc --json fpga_top.json --fasm fpga_top.fasm --freq 100 --timing-allow-fail
fasm2frames --part xc7a100tcsg324-1 --db-root "$PRJXRAY_DB_DIR/artix7" fpga_top.fasm > fpga_top.frames
xc7frames2bit --part_file "$PRJXRAY_DB_DIR/artix7/xc7a100tcsg324-1/part.yaml" --part_name xc7a100tcsg324-1 --frm_file fpga_top.frames --output_file fpga_top.bit
openFPGALoader -b nexys_a7_100 fpga_top.bit
```
- `sw[15:0]` sets the step size (shown in decimal on the left 4-digit display).
- `led[15:0]` (binary) and the right 4-digit display (decimal) count up by `sw` (`sw = 0` pauses; `btnc` resets).
---
## Acknowledgments
- Architecture inspired by [nand2tetris](https://www.nand2tetris.org/) and MHRD.
- 7-segment display driver in `fpga/seven_seg/` adapted from [Avinashabroy/Seven_Segment_Display_FPGA_Project](https://github.com/Avinashabroy/Seven_Segment_Display_FPGA_Project) (MIT License).

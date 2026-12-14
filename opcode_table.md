# ALU Opcode Table

| Opcode `[3:0]` | Invert A (`op[3]`) | Invert B + Cin (`op[2]`) | Op (`op[1]`) | Post-Invert (`op[0]`) | Functional Result |
| :---: | :---: | :---: | :---: | :---: | :--- |
| `0000` | No | No | Add | No | `A + B` (Addition) |
| `0001` | No | No | Add | Yes | `~(A + B)` (NOR Addition) |
| `0010` | No | No | NAND | No | `~(A & B)` (NAND) |
| `0011` | No | No | NAND | Yes | `A & B` (AND) |
| `0100` | No | Yes | Add | No | `A - B` (2's Comp Subtraction) |
| `0101` | No | Yes | Add | Yes | `~(A - B)` |
| `0110` | No | Yes | NAND | No | `~(A & ~B)` |
| `0111` | No | Yes | NAND | Yes | `A & ~B` |
| `1000` | Yes | No | Add | No | `B - A - 1` (1's Comp `B - A`) |
| `1001` | Yes | No | Add | Yes | `A - B` (via identity `~(~A + B)`) |
| `1010` | Yes | No | NAND | No | `~(~A & B)` |
| `1011` | Yes | No | NAND | Yes | `~A & B` |
| `1100` | Yes | Yes | Add | No | `-(A + B) - 1` |
| `1101` | Yes | Yes | Add | Yes | `A + B` (Double Negative) |
| `1110` | Yes | Yes | NAND | No | `A \| B` (OR via De Morgan's) |
| `1111` | Yes | Yes | NAND | Yes | `~(A \| B)` (NOR) |

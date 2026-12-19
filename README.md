# 32-bit MIPS Processor

I built a five-stage, in-order MIPS processor in Verilog to learn how instructions move through a pipeline and how hardware handles dependencies between them. The core supports 17 instructions and uses separate instruction and data memories. I’m using AMD Vivado for RTL simulation.

**Status** — The RTL implementation is complete. I plan to finish simulation verification in Vivado soon.

## Pipeline

All five stages share one clock. Four pipeline registers carry operands, control signals, and valid bits between stages.

| Stage | Operation |
| --- | --- |
| Instruction Fetch (IF) | Read the instruction at the program counter (PC) and advance the PC by four bytes during sequential execution. |
| Instruction Decode (ID) | Decode the instruction, read up to two registers, and extend the immediate to 32 bits. |
| Execute (EX) | Select forwarded operands, perform the ALU operation, and resolve branches and jumps. |
| Memory Access (MEM) | Read or write a 32-bit word at the address calculated by the ALU. |
| Writeback (WB) | Write the ALU result or loaded word to the destination register. |

## Hazard Handling

- **Forwarding** lets Execute use results from EX/MEM and MEM/WB. When both stages have a result for the same register, the newer instruction takes priority. The core also forwards store data and branch operands.
- **Load-use stalls** hold the PC and IF/ID for one cycle and insert an empty slot into ID/EX. This gives the load time to reach MEM/WB before the dependent instruction executes.
- **Writeback bypassing** lets Decode capture a value on the same clock edge that Writeback updates the register file.
- **Control hazards** are resolved in Execute. A taken branch or jump redirects the PC and clears the valid bits in IF/ID and ID/EX, discarding both younger instructions.

## Instruction Set

The core uses a textbook-style subset of MIPS32 encodings. Branches and jumps have no delay slots. Addition and subtraction wrap at 32 bits.

| Group | Instructions |
| --- | --- |
| Arithmetic | `addu`, `subu`, `addiu` |
| Bitwise logic | `and`, `or`, `xor`, `andi`, `ori` |
| Shifts and constants | `sll`, `srl`, `lui` |
| Signed comparison | `slt` |
| Memory access | `lw`, `sw` |
| Control flow | `beq`, `bne`, `j` |

## Registers and Memory

The register file has 32 general-purpose registers, each 32 bits wide, with two read ports and one write port. Register 0 always reads as zero. A synchronous reset clears the register file, returns the PC to address zero, and empties the pipeline.

Instruction memory and data memory each hold 1,024 words (4 KiB). Both use byte addresses, with aligned word accesses from `0x00000000` through `0x00000FFC`. Reads are combinational, and data memory writes occur on the rising clock edge.

## RTL Modules

| Module | Responsibility |
| --- | --- |
| `mips_top` | Connects the core and both memories |
| `mips_core` | Manages the PC, pipeline registers, forwarding paths, and redirects |
| `decoder` | Extracts instruction fields and generates control signals |
| `register_file` | Stores the general-purpose registers |
| `alu` | Performs arithmetic, logic, shifts, and signed comparisons |
| `hazard_unit` | Selects forwarding sources and detects load-use dependencies |
| `instruction_memory` | Loads the program and supplies instructions to Fetch |
| `data_memory` | Handles aligned word loads and stores |

## Example Program

At startup, instruction memory loads `program.mem` using `$readmemh`. Each line contains one 32-bit instruction encoded as eight hexadecimal digits.

```text
24080005
24090007
```

These instructions load 5 into `$t0` and 7 into `$t1`.

```asm
addiu $t0, $zero, 5
addiu $t1, $zero, 7
```

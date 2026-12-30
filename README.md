# 8-bit CPU with Instruction and Data Caches (Verilog)

An 8-bit single-cycle CPU with a direct-mapped instruction cache and a write-back data cache, written in Verilog and simulated with Icarus Verilog. Built as a two-person project for CO224 Computer Architecture, University of Peradeniya.

This is a **simulation model**: it uses `#` delays to imitate hardware latency and has not been synthesised for an FPGA.

## Architecture

```mermaid
flowchart LR
    CPU["CPU<br/>control, ALU, 8x8 registers, PC"]
    CPU <-->|PC / instruction| IC["Instruction cache<br/>128 B, 16 B blocks"]
    IC <--> IM["Instruction memory<br/>1 KB"]
    CPU <-->|address / data| DC["Data cache<br/>32 B, 4 B blocks, write-back"]
    DC <--> DM["Data memory<br/>256 B"]
```

| | Instruction cache | Data cache |
|---|---|---|
| Mapping | Direct-mapped, 8 blocks | Direct-mapped, 8 blocks |
| Address split | 3-bit tag, 3-bit index, 2-bit word offset | 3-bit tag, 3-bit index, 2-bit byte offset |
| State bits | Valid | Valid, dirty |
| Block transfer from memory | 80 cycles | 20 cycles (plus 20 to write back a dirty block) |

A cache miss stalls the CPU: the PC holds, and register writes are blocked until the access hits.

## Instruction set

Every instruction is 32 bits: `opcode [31:24] | RD or offset [23:16] | RT [15:8] | RS or immediate [7:0]`

| Opcode | Instruction | Effect |
|---|---|---|
| `0x00` | `loadi rd imm` | rd = imm |
| `0x01` | `mov rd rs` | rd = rs |
| `0x02` | `add rd rt rs` | rd = rt + rs |
| `0x03` | `sub rd rt rs` | rd = rt - rs |
| `0x04` | `and rd rt rs` | rd = rt & rs |
| `0x05` | `or rd rt rs` | rd = rt \| rs |
| `0x06` | `j offset` | PC = PC + 4 + 4 x offset |
| `0x07` | `beq offset rt rs` | branch if rt == rs |
| `0x08` | `lwd rd rs` | rd = mem[rs] |
| `0x09` | `lwi rd imm` | rd = mem[imm] |
| `0x0A` | `swd rt rs` | mem[rs] = rt |
| `0x0B` | `swi rt imm` | mem[imm] = rt |

## Layout

```
rtl/        CPU, caches and memories (top level: cpu_system.v)
tb/         Testbench
programs/   Example program in machine code
tests/      Self-checking tests
```

## Run it

Needs Icarus Verilog 12 and Python 3.

```bash
python tests/run_tests.py          # builds, then runs directed and random tests
vvp build/cpu_tb.vvp +prog=programs/lab6_demo.mem +wave
gtkwave build/cpu_tb.vcd           # optional: view the waveform
```

## Verification

`tests/run_tests.py` runs each program on the Verilog CPU and on a small Python model of the instruction set, then compares all 8 registers, all 256 bytes of data memory and the final PC. It has 5 directed tests (ALU, stalls, back-to-back stores with eviction, a load into its own address register, a loop) and 100 random programs by default.

## Revision history

- **June-July 2025:** original coursework.
- **December 2026:** revised for publication.
  - `and` and `or` now write their result, and `or` uses the OR unit
  - fixed a race that could make `beq` branch wrongly
  - stalls now block register writes and stale memory accesses
  - fixed an instruction cache race that could return a word from the previous block
  - each cache drives `busywait` from one place
  - rewrote the block-based data memory, added the top-level module and the test suite

## Credits

- Suthail A.L.M. ([EngSuthail](https://github.com/EngSuthail)) and Saabith A.M.M., Group 30
- Memory modules supplied with the CO224 labs: Dr. Isuru Nawinne and Dr. Kisaru Liyanage

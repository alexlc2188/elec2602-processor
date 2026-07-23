# Custom 16-bit FSM-Based Processor with Packed SIMD

A custom 16-bit processor implemented in Verilog, built for ELEC2602 (University of Sydney) and targeting a DE1-SoC FPGA board. Group project — [add teammates' names/GitHub handles here if they're okay being credited].

## Overview

The processor is built around a finite state machine control unit (`FSM.v`, `FSM_ctrl.v`, `next_state.v`) driving a datapath with a register file, ALU, program counter, stack pointer, and instruction/data memory. It supports arithmetic (ADD, SUB, MUL), data movement (LDI, MOV), branching (JNZ, JN), and stack operations (PUSH, POP, CALL, RET).

## SIMD Extension

Extended the base instruction set with packed SIMD instructions — `VADD` and `VSUB` — that reinterpret each 16-bit register as two 8-bit lanes and operate on both simultaneously:

```verilog
3'b011: result = {a[15:8] + b[15:8], a[7:0] + b[7:0]}; // VADD packed
3'b100: result = {a[15:8] - b[15:8], a[7:0] - b[7:0]}; // VSUB packed
```

Each instruction added two new opcodes (`5'b01110`, `5'b01111`) and a 3-state FSM sequence (load → packed ALU op → writeback), letting one instruction process two 8-bit data elements per cycle instead of one at a time.

## Structure

- `my_processor.v` — top-level processor, wires the datapath together
- `ALU.v` — arithmetic/logic unit, including the packed SIMD ops
- `FSM.v` / `FSM_ctrl.v` / `next_state.v` — finite state machine control unit
- `PC.v`, `stack_pointer.v`, `status_register.v`, `reg16.v` — datapath registers
- `instruction_memory.v`, `instruction_register.v`, `data_memory.v` — memory
- `de1_soc_top.v`, `decoder_7seg.v`, `button_debounce.v` — DE1-SoC board I/O
- `top_mod_TB.v` — testbench

## Tools

Verilog, Intel Quartus Prime (DE1-SoC / Cyclone V target).

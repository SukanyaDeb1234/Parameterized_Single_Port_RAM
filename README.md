
# Parameterized Single-Port RAM Design in Verilog

## Overview

Designed and verified a scalable, parameterized single-port RAM using Verilog HDL. The design implements an SRAM-style interface with chip select, write enable, output enable, synchronous write operation, combinational read access, and a bidirectional tri-state data bus.

The design was functionally verified using a self-checking randomized testbench and synthesized using AMD Vivado targeting an Artix-7 FPGA. Multiple memory configurations were evaluated to study distributed memory inference, FPGA resource utilization, and timing behavior.

## Features

- Parameterized address and data widths.
- Configurable memory depth (`2^ADDR_WIDTH`).
- Single-port memory architecture.
- Synchronous write operation.
- Combinational read operation.
- SRAM-style CS, WE, and OE control signals.
- Bidirectional tri-state data bus.
- Randomized self-checking testbench.
- Reference-memory-based data integrity checking.
- Read and write address coverage tracking.
- FPGA synthesis and resource utilization analysis.
- Post-implementation timing analysis.

## Architecture

The RAM uses the following interface:

| Signal | Description |
|---|---|
| `clk` | Clock input |
| `cs` | Chip select |
| `we` | Write enable |
| `oe` | Output enable |
| `addr` | Memory address input |
| `data` | Bidirectional data bus |

### Memory Operation

| CS | WE | OE | Operation |
|---|---|---|---|
| 0 | X | X | RAM not selected |
| 1 | 1 | X | Write data at selected address |
| 1 | 0 | 1 | Read data from selected address |
| 1 | 0 | 0 | RAM releases the data bus |

Writes occur on the rising edge of the clock. Reads are combinational and do not require a clock edge.

The data bus is released using the high-impedance (`Z`) state when the RAM is not driving it.

## Parameterization

The design uses two parameters:

- `ADDR_WIDTH`: Determines the number of address bits and memory depth.
- `DATA_WIDTH`: Determines the number of bits stored at each memory location.

Memory depth:

`DEPTH = 2^ADDR_WIDTH`

Memory capacity:

`DEPTH × DATA_WIDTH`

The current RTL and testbench configuration is 128 × 16.

## Verification

A self-checking Verilog testbench was developed to verify the RAM functionality.

The testbench includes:

1. Initialization of all memory locations through write transactions.
2. Read-back verification of initialized data.
3. Randomized read and write transactions.
4. A reference memory model for expected-data comparison.
5. Read and write address coverage tracking.
6. High-impedance data bus verification.
7. Automatic error reporting.

The initial 16 × 8 simulation completed with zero reported errors.

The 128 × 16 simulation log showed successful read-back comparisons for all 128 addresses, successful randomized read checks, high-impedance bus verification, and complete read/write address coverage.

## FPGA Synthesis and Resource Analysis

**Tool:** AMD Vivado 2025.1  
**Target FPGA:** AMD/Xilinx Artix-7  
**Device:** XC7A35T-CSG324-1

Multiple configurations of the same parameterized RTL were synthesized.

### Synthesis Results

| Configuration | Capacity | Distributed RAM LUTs | Logic LUTs | Total LUTs | FFs | BRAM |
|---|---:|---:|---:|---:|---:|---:|
| 16 × 8 | 128 bits | 8 | 2 | 10 | 0 | 0 |
| 32 × 8 | 256 bits | 8 | 2 | 10 | 0 | 0 |
| 64 × 8 | 512 bits | 8 | 2 | 10 | 0 | 0 |
| 128 × 16 | 2048 bits | 32 | 2 | 34 | 0 | 0 |

### Memory Inference

Vivado inferred LUT-based distributed RAM rather than dedicated Block RAM.

The synthesis reports identified:

- `RAMS32` primitives for the 16 × 8 and 32 × 8 configurations.
- `RAMS64E` primitives for the 64 × 8 and 128 × 16 configurations.
- 32 `RAMS64E` primitives for the 128 × 16 configuration.
- 16 `MUXF7` primitives for the 128 × 16 configuration.

The results demonstrate that resource utilization depends on the depth and width of the memory and the available FPGA memory primitives.

## Timing Constraints and Implementation

Timing analysis was performed using Vivado XDC constraints.

The final implementation experiment used the following assumed timing conditions:

| Parameter | Value |
|---|---:|
| Clock period | 18 ns |
| Clock frequency | 55.56 MHz |
| Maximum input delay | 4.0 ns |
| Minimum input delay | 3.5 ns |
| Maximum output delay | 2.0 ns |
| Minimum output delay | 0 ns |

These are assumed external interface timing conditions and not measured board-level specifications.

### Post-Implementation Timing Results

| Metric | Result |
|---|---:|
| Worst Negative Slack (WNS) | +2.867 ns |
| Total Negative Slack (TNS) | 0 ns |
| Worst Hold Slack (WHS) | +0.043 ns |
| Total Hold Slack (THS) | 0 ns |
| Pulse Width Slack | +7.750 ns |
| Setup failing endpoints | 0 |
| Hold failing endpoints | 0 |

All user-specified timing constraints were met in the final routed implementation experiment.

The hold timing margin was relatively small and should be considered when evaluating other interface timing assumptions.

## Repository Structure

```text
Parameterized_Single_Port_RAM/
│
├── rtl/
│   └── single_port_ram.v
│
├── tb/
│   └── tb_single_port_ram.v
│
├── constraints/
│   └── ram_timing.xdc
│
├── reports/
│   ├── synthesis/
│   └── implementation/
│
├── docs/
│
├── scripts/
│
├── README.md
└── .gitignore
```

## Limitations

- Functional simulation and FPGA synthesis were performed using Vivado.
- Implementation analysis targeted an Artix-7 FPGA device.
- No physical FPGA board was used.
- Hardware programming and physical board-level validation were not performed.
- Timing results are based on the stated XDC assumptions.

## Tools and Technologies

- Verilog HDL
- AMD Vivado 2025.1
- AMD/Xilinx Artix-7 FPGA architecture
- Vivado Simulator (XSim)
- FPGA Synthesis and Timing Analysis

# 2x2 Matrix Multiplication Accumulator

**ECE 128 – FPGA Laboratory | Final Project, Group 8**  
Lehigh University, Fall 2026  
Mahir Ashab Enan and Navjot Bains

## Overview

For our final project, we designed a 2x2 matrix multiplication accumulator in Verilog and targeted the Basys 3 FPGA. The user enters two matrices using the switches and saves them in RAM. A control unit handles the calculation, stores the results in a second RAM, and allows the user to view each result on the seven-segment display.

## Design

We used two multipliers and one adder to calculate each element of the result matrix. Instead of creating separate arithmetic hardware for all four results, we reuse the same accumulator.

```mermaid
flowchart LR
    A[Input RAM] --> B[Register File] --> C[Accumulator] --> D[Output RAM]
    D --> E[Binary to BCD] --> F[7-Segment Display]
    G[Control Unit / FSM] --> A
    G --> B
    G --> C
    G --> D
```

Each input is an unsigned 4-bit number (0–15). Since the largest possible result is 15 × 15 + 15 × 15 = 450, we used a 9-bit accumulator and output RAM to avoid overflow.

The FSM loads four operands, multiplies the two pairs, adds the products, and writes the result to RAM. This takes seven clock cycles per element, or 28 cycles (280 ns at 100 MHz) for the entire matrix, excluding button debounce and display refresh.

## Repository structure

| Folder | Contents |
| --- | --- |
| `rtl/` | Verilog design modules, including RAM, accumulator, FSM and display driver |
| `sim/` | Self-checking Verilog testbenches |
| `constraints/` | Basys 3 pin assignments and clock constraint |
| `docs/images/` | Simulation and implementation screenshots |

## Simulation results

We tested the design in Vivado 2023.1. The matrix core testbench completed with no errors, including reset and restart tests.

| Test case | Expected result | Simulation result |
| --- | --- | --- |
| Standard multiplication | 19, 22, 43, 50 | 19, 22, 43, 50 |
| Maximum inputs (15) | 450, 450, 450, 450 | 450, 450, 450, 450 |
| Zero matrix | 0, 0, 0, 0 | 0, 0, 0, 0 |
| Identity matrix | 1, 2, 3, 4 | 1, 2, 3, 4 |

![Matrix core simulation](docs/images/matrix_core.png)

We also tested the [binary-to-BCD converter](docs/images/bin2bcd.webp) for all 512 possible inputs, the [seven-segment display](docs/images/seven_segment.png), the [button debouncer](docs/images/button_debounce.png), and the [integrated system](docs/images/basys3_top.png). All five testbenches showed zero errors. The other component testbenches are included in the repository but their individual results are not reported here.

## Implementation results

| Resource | After synthesis | After implementation |
| --- | ---: | ---: |
| LUTs | 137 | 133 (0.64%) |
| Flip-flops | 200 | 200 (0.48%) |
| I/O pins | 27 | 27 |
| Clock buffers | 1 | 1 |

Vivado reported a setup slack of 5.754 ns and a hold slack of 0.118 ns, with zero failing endpoints. All specified timing constraints were met.

[Resource utilization](docs/images/utilization.png) · [Timing summary](docs/images/timing.png)

## Running the project

1. Create an RTL project in Vivado for the Basys 3 (`xc7a35tcpg236-1` for the standard board).
2. Add the files in `rtl/` as design sources and those in `sim/` as simulation sources.
3. Add `constraints/basys3.xdc` and set `basys3_top` as the design top.
4. Set `matrix_core_tb` as the simulation top, run behavioral simulation, and use `run all`.
5. Run synthesis, implementation and bitstream generation, then program the board through Hardware Manager.

## Using the Basys 3

| Control | Function |
| --- | --- |
| SW0–SW3 | Input value |
| SW4–SW6 | Input RAM address |
| SW7–SW8 | Result selection |
| BTNU | Save input to RAM |
| BTNC | Start multiplication |
| BTND | Reset |
| LED0 / LED1 | Done / Busy |

For example, multiplying the following matrices should give:

```text
    [1  2]   [5  6]   [19  22]
    [3  4] x [7  8] = [43  50]
```

Reset the board once. For each row below, turn on only the listed switches and press and release BTNU.

| Value | Switches ON |
| --- | --- |
| A11 = 1 | SW0 |
| A12 = 2 | SW4, SW1 |
| A21 = 3 | SW5, SW1, SW0 |
| A22 = 4 | SW5, SW4, SW2 |
| B11 = 5 | SW6, SW2, SW0 |
| B12 = 6 | SW6, SW4, SW2, SW1 |
| B21 = 7 | SW6, SW5, SW2, SW1, SW0 |
| B22 = 8 | SW6, SW5, SW4, SW3 |

Turn all switches off and press BTNC. Once LED0 lights up, use the following switches to select the expected result. No additional button presses are needed.

| SW8 | SW7 | Expected display |
| --- | --- | ---: |
| OFF | OFF | 19 |
| OFF | ON | 22 |
| ON | OFF | 43 |
| ON | ON | 50 |

Synthesis, implementation and bitstream generation are complete. The results above are verified in simulation; physical board results are not recorded here.

## References

- ECE 128 lectures and final project instructions, Dr. Jannatun Naher.
- [Digilent Basys 3 constraints](https://github.com/Digilent/digilent-xdc/blob/master/Basys-3-Master.xdc)

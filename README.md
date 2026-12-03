# Lab 2 – Binary-to-BCD (Double Dabble) & BCD Calculator

**Target Board:** Digilent Nexys A7-100T  
**Toolchain:** Xilinx Vivado  

## Overview
This project implements a combinational 8-bit binary-to-BCD converter (`bin2bcd`) using the **double dabble** (shift-add-3) algorithm, verifies it with a Verilog testbench (`bin2bcd_tb`), and integrates it with the Lab 1 calculator (`simple_calc`) to display results in 12-bit Binary-Coded Decimal (BCD) on the Nexys A7-100T FPGA—including negative sign handling for signed subtraction results.

---

## Architecture & Module Hierarchy

### Part 1: Combinational Binary-to-BCD Converter (`bin2bcd`)
* **`add_3`**: Purely combinational 4-bit block (`A[3:0]` to `S[3:0]`) implementing the shift-add-3 rule: passes values `<= 4` (`4'b0100`) unchanged and adds `3` (`4'b0011`) when `A >= 5` (`4'b0101` through `4'b1001`).
* **Combinational Shift Wiring**: Bit shifts are implemented structurally via wire routing and left shifts with zero-fill at the least significant bit rather than sequential registers.
* **`bin2bcd`**: Converts an 8-bit unsigned binary input (`bin[7:0]`, range `0` to `255`) into a 12-bit BCD output (`bcd[11:0]`, representing hundreds `[11:8]`, tens `[7:4]`, and ones `[3:0]` digits) using chained `add_3` instances and shift connections.

### Part 2: BCD Calculator (`simple_calc`)
Extends the previous calculator design while keeping its core arithmetic blocks (`adder_subtractor`, `csa_multiplier`, and multiplexer selection):
* **Inputs**:
  * `X[3:0]`, `Y[3:0]`: 4-bit operands
  * `op_sel[1:0]`: `00` = Add, `01` = Subtract, `1x` = Multiply
* **Signed & Negative Handling**: Because `bin2bcd` converts unsigned magnitudes, negative subtraction results (e.g., when `X < Y` in signed two's-complement interpretation) are converted to their positive magnitude via two's complement before entering `bin2bcd`, and a dedicated negative-sign indicator (`LED13`) signals that the displayed BCD magnitude is negative.
* **Outputs**:
  * `result[11:0]`: 12-bit BCD output (`LED11–LED0`)
  * Negative indicator (`LED13`), adder/subtractor `carry_out` (`LED14`), and adder/subtractor `overflow` (`LED15`)

---

## Board I/O Mapping (Nexys A7-100T)

| Signal | Direction | Board I/O | Description |
| :--- | :--- | :--- | :--- |
| `X[3:0]` | Input | `SW3 – SW0` | 4-bit operand X |
| `Y[3:0]` | Input | `SW7 – SW4` | 4-bit operand Y |
| `op_sel[1:0]` | Input | `SW15 – SW14` | `00`: Add, `01`: Subtract, `1x`: Multiply |
| `result[11:0]` | Output | `LED11 – LED0` | 12-bit BCD result (Hundreds / Tens / Ones) |
| Negative Sign | Output | `LED13` | Asserted when the result is negative |
| `carry_out` | Output | `LED14` | `carry_out` from the adder/subtractor |
| `overflow` | Output | `LED15` | `overflow` from the adder/subtractor |

---

## Verification & Deliverables

### 1. Testbench Simulation (`bin2bcd_tb`)
* Verified `bin2bcd` across representative and boundary 8-bit inputs (including `0`, `12`, `15`, `255`, and intermediate values) against expected 12-bit BCD outputs (`000` to `255`).
* **Simulation Screenshot:** `<!-- Embed testbench waveform screenshot here, e.g. ![bin2bcd Simulation](images/bin2bcd_tb.png) -->`

### 2. Part 2 Black-Box Block Diagram
* **Block Diagram Sketch:** `<!-- Embed Part 2 black-box simple_calc block diagram sketch here, e.g. ![Part 2 Block Diagram](images/part2_block_diagram.png) -->`

### 3. FPGA Hardware Verification
* Programmed the Nexys A7-100T with the updated constraints (`.xdc`) and tested addition (`op_sel = 00`), subtraction (`op_sel = 01`, including negative results with `LED13`), and multiplication (`op_sel = 1x`), checking `LED11–LED0`, `LED13`, `LED14`, and `LED15`.
* **Demonstration Video:** `<!-- Add link to working calculator demo video here -->`

---

## Repository Contents
* `add_3.v` – Combinational add-3 module (`>= 5` adds `3`)
* `bin2bcd.v` – Combinational 8-bit binary to 12-bit BCD converter (double dabble)
* `bin2bcd_tb.v` – Testbench verifying `bin2bcd`
* `simple_calc.v` – Modified top-level calculator with 12-bit BCD output and negative sign flag
* Supporting modules (`half_adder.v`, `full_adder.v`, `rca_nbit.v`, `adder_subtractor.v`, `mq_4bit.v`, `csa_multiplier.v`, `mux_2x1_8bit.v`, etc.)
* Constraints file (`.xdc`) for Nexys A7-100T

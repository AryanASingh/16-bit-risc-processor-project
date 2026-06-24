# 16-Bit 2-Stage Pipelined RISC Processor

A 16-bit 2-stage pipelined RISC processor implemented in Verilog HDL. Integrates datapath, control logic, pipeline register, register file, ALU, instruction memory, and data memory into a fully simulated and synthesized digital system.

![Language](https://img.shields.io/badge/Language-Verilog%20HDL-blue) ![Tool](https://img.shields.io/badge/Tool-Xilinx%20Vivado-orange) ![Status](https://img.shields.io/badge/Status-Completed-brightgreen) ![Domain](https://img.shields.io/badge/Domain-VLSI%20Design-purple) ![Pipeline](https://img.shields.io/badge/Pipeline-2--Stage-teal)

---

## RTL Schematic

<img width="1259" height="463" alt="RTL Schematic" src="https://github.com/user-attachments/assets/c2c5118a-889b-420f-bdc2-604fc8fc2064" />

---

## Simulation Waveform

<img width="1253" height="639" alt="Simulation Waveform" src="https://github.com/user-attachments/assets/19a971d0-11db-4c8a-b4a9-2dfbfa74c52e" />

---

## Implementation Report

<img width="1094" height="615" alt="Implementation Report" src="https://github.com/user-attachments/assets/69afe672-e730-4bb4-a295-97687fb78aa6" />

---

## Architecture Overview

| Parameter | Value |
|-----------|-------|
| Data Width | 16-bit |
| Pipeline Stages | 2 (Fetch + Execute/Writeback) |
| Instructions | 6 (ADD, SUB, AND, OR, LOAD, STORE) |
| Register File | 8 × 16-bit (R0 hardwired = 0) |
| Instruction Memory | 64-word ROM |
| Data Memory | 64-word RAM |
| ISA Opcode | 4-bit |
| Clock Frequency | 100 MHz (10 ns period) |

---

## Components

| Module | Description |
|--------|-------------|
| `program_counter.v` | 16-bit PC, increments by 1 each cycle, resets to 0x0000 on rst |
| `instruction_memory.v` | 64-word ROM, stores 16-bit program words pre-loaded in initial block |
| `if_ex_pipeline_reg` | Two 16-bit registers (IF_EX_instruction, IF_EX_pc), latched on posedge clk |
| `control_unit.v` | Decodes 4-bit opcode → 6 control signals: reg_write, mem_to_reg, mem_read, mem_write, alu_src, alu_op[2:0] |
| `register_file.v` | 8×16-bit registers, R0 hardwired = 0, writes on posedge clk when reg_write=1 |
| `alu.v` | 16-bit combinational ALU: ADD/SUB/AND/OR, outputs 16-bit result + zero flag |
| `data_memory.v` | 64-word RAM, pre-loaded: ram[16]=0x0025 (37), ram[17]=0x0013 (19) |
| `risc_top.v` | Top-level integration wiring all 9 modules with explicit port connections |

---

## Instruction Set Architecture (ISA)

**Instruction Word Format (16-bit):**

```
[15:12] Opcode  |  [11:9] Rd  |  [8:6] Rs1  |  [5:3/5:0] Rs2/Imm  |  [2:0]
```

| Opcode | Mnemonic | Type | Operation | Control Signals |
|--------|----------|------|-----------|-----------------|
| 4'b0000 | ADD | R-type | Rd = Rs1 + Rs2 | reg_write=1, alu_op=000 |
| 4'b0001 | SUB | R-type | Rd = Rs1 − Rs2 | reg_write=1, alu_op=001 |
| 4'b0010 | AND | R-type | Rd = Rs1 & Rs2 | reg_write=1, alu_op=010 |
| 4'b0011 | OR | R-type | Rd = Rs1 \| Rs2 | reg_write=1, alu_op=011 |
| 4'b0100 | LOAD | I-type | Rd = Mem[Rs+Imm] | reg_write=1, alu_src=1, mem_to_reg=1, mem_read=1 |
| 4'b0101 | STORE | I-type | Mem[Rs+Imm] = Rd | mem_write=1, alu_src=1 |

> **Sign Extension:** For I-type instructions, 6-bit immediate (bits [5:0]) is sign-extended to 16-bit:
> `sign_ext_imm = {{10{IF_EX_instruction[5]}}, IF_EX_instruction[5:0]}`

---

## 2-Stage Pipeline Design

| Stage | Components | Operations |
|-------|------------|------------|
| **Fetch** | Program Counter, Instruction Memory | PC → IF_EX_pc, Instruction → IF_EX_instruction |
| **IF/EX Reg** | 16-bit IF_EX_instruction, 16-bit IF_EX_pc | Latched on posedge clk, cleared on reset |
| **Execute/WB** | Control Unit, Register File, ALU, Data Memory | Decode → Read RF → ALU compute → Mem R/W → Writeback |

**Key Interconnect Signals:**
- `pc[15:0]` → Instruction Memory address input
- `instruction[15:0]` → latched into `IF_EX_instruction` on posedge clk
- `opcode[3:0]` = `IF_EX_instruction[15:12]` → decoded by Control Unit
- `write_back_data` → `(mem_to_reg) ? mem_read_data : alu_result`

---

## Project Structure

```
16-bit-risc-processor-project/
├── src/
│   ├── program_counter.v       # 16-bit PC module
│   ├── instruction_memory.v    # 64-word ROM
│   ├── control_unit.v          # Opcode decoder (6 control signals)
│   ├── register_file.v         # 8×16-bit register file
│   ├── alu.v                   # 16-bit combinational ALU
│   ├── data_memory.v           # 64-word RAM
│   ├── risc_top.v              # Top-level integration
│   └── risc_top_tb.v           # Testbench (5 assertions)
└── README.md
```

---

## Verilog Source

### program_counter.v

```verilog
`timescale 1ns / 1ps
module program_counter(
    input clk,
    input rst,
    output reg [15:0] pc
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 16'h0000;
        else
            pc <= pc + 16'd1; // Word-aligned tracking
    end
endmodule
```

### control_unit.v

```verilog
`timescale 1ns / 1ps
module control_unit(
    input  [3:0] opcode,
    output reg   reg_write,
    output reg   mem_to_reg,
    output reg   mem_read,
    output reg   mem_write,
    output reg   alu_src,
    output reg [2:0] alu_op
);
    always @(*) begin
        // Safe Default Values (prevents latches)
        reg_write = 1'b0; mem_to_reg = 1'b0;
        mem_read  = 1'b0; mem_write  = 1'b0;
        alu_src   = 1'b0; alu_op     = 3'b000;

        case (opcode)
            4'b0000: begin reg_write = 1'b1; alu_op = 3'b000; end // ADD
            4'b0001: begin reg_write = 1'b1; alu_op = 3'b001; end // SUB
            4'b0010: begin reg_write = 1'b1; alu_op = 3'b010; end // AND
            4'b0011: begin reg_write = 1'b1; alu_op = 3'b011; end // OR
            4'b0100: begin                                          // LOAD
                reg_write = 1'b1; alu_src = 1'b1;
                mem_to_reg = 1'b1; mem_read = 1'b1; alu_op = 3'b000;
            end
            4'b0101: begin mem_write = 1'b1; alu_src = 1'b1; alu_op = 3'b000; end // STORE
            default: ;
        endcase
    end
endmodule
```

### alu.v

```verilog
`timescale 1ns / 1ps
module alu(
    input  [15:0] a,
    input  [15:0] b,
    input  [2:0]  alu_op,
    output reg [15:0] result,
    output zero
);
    always @(*) begin
        case (alu_op)
            3'b000: result = a + b;  // ADD
            3'b001: result = a - b;  // SUB
            3'b010: result = a & b;  // AND
            3'b011: result = a | b;  // OR
            default: result = 16'h0000;
        endcase
    end
    assign zero = (result == 16'h0000);
endmodule
```

### register_file.v

```verilog
`timescale 1ns / 1ps
module register_file(
    input clk, rst, reg_write,
    input  [2:0]  read_reg1, read_reg2, write_reg,
    input  [15:0] write_data,
    output [15:0] read_data1, read_data2
);
    reg [15:0] rf [0:7];
    integer i;

    // R0 hardwired to 0
    assign read_data1 = (read_reg1 == 3'b000) ? 16'h0000 : rf[read_reg1];
    assign read_data2 = (read_reg2 == 3'b000) ? 16'h0000 : rf[read_reg2];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                rf[i] <= 16'h0000;
        end else if (reg_write && (write_reg != 3'b000))
            rf[write_reg] <= write_data;
    end
endmodule
```

---

## Test Program — Instruction Memory

5-instruction assembly program executing in 6 clock cycles:

| Addr | ROM Val | Mnemonic | Operation | Expected Result |
|------|---------|----------|-----------|-----------------|
| rom[0] | 0x4210 | LOAD R1, 0x10 | R1 = Mem[R0+0x10] | R1 = 0x0025 (37) |
| rom[1] | 0x4411 | LOAD R2, 0x11 | R2 = Mem[R0+0x11] | R2 = 0x0013 (19) |
| rom[2] | 0x0650 | ADD R3, R1, R2 | R3 = R1 + R2 | R3 = 0x0038 (56) |
| rom[3] | 0x5612 | STORE R3, 0x12 | Mem[R0+0x12] = R3 | RAM[0x12] = 0x0038 |
| rom[4] | 0x2850 | AND R4, R1, R2 | R4 = R1 & R2 | R4 = 0x0001 (1) |
| rom[5] | 0x0000 | NOP | — | — |

### 2-Stage Pipeline Execution Trace

| Cycle | Fetch Stage | Execute Stage |
|-------|-------------|---------------|
| 1 | LOAD R1 (rom[0]) | — (reset bubble) |
| 2 | LOAD R2 (rom[1]) | LOAD R1 executes → R1=0x0025 |
| 3 | ADD R3 (rom[2]) | LOAD R2 executes → R2=0x0013 |
| 4 | STORE R3 (rom[3]) | ADD R3 executes → R3=0x0038 |
| 5 | AND R4 (rom[4]) | STORE executes → RAM[0x12]=0x0038 |
| 6 | NOP | AND R4 executes → R4=0x0001 |

---

## Waveform Analysis — Verification Results

| Assertion | Expected | Waveform Value | Operation | Status |
|-----------|----------|----------------|-----------|--------|
| tb_rf_r1 (R1) | 0x0025 (37) | 0025 | LOAD R1 from Mem[0x10] | ✅ PASS |
| tb_rf_r2 (R2) | 0x0013 (19) | 0013 | LOAD R2 from Mem[0x11] | ✅ PASS |
| tb_rf_r3 (R3) | 0x0038 (56) | 0038 | ADD R3 = R1+R2 (37+19=56) | ✅ PASS |
| tb_ram_at_0x12 | 0x0038 (56) | 0038 | STORE R3 → RAM[0x12] | ✅ PASS |
| tb_rf_r4 (R4) | 0x0001 (1) | 0001 | AND 0x0025 & 0x0013 = 0x0001 | ✅ PASS |

**Key Waveform Observations:**
- PC increments correctly: 0000 → 0001 → 0002 → ... → 0008 over 100 ns
- IF_EX pipeline register shows 1-cycle latency: raw_instruction leads pipe_ex_instruction by one cycle
- `tb_reg_write` correctly HIGH during LOAD and ADD, LOW during STORE
- `tb_mem_read` asserts during LOAD instructions (cycles 2 & 3); `tb_mem_write` asserts during STORE (cycle 5)
- `write_back_data` sequence: 0000 → 0025 → 0013 → 0038 → 0012 → 0001 → 0000

---

## Resource Utilization (Estimated — 7-Series FPGA)

| Resource | Used | Available | Utilization |
|----------|------|-----------|-------------|
| LUTs | ~42 | 20800 | ~0.2% |
| FFs | ~32 | 41600 | ~0.08% |
| BRAM | 0 | 50 | 0% |
| DSP | 0 | 90 | 0% |
| IO Pads | 4 | 106 | 3.8% |

## Power & Timing Analysis

| Parameter | Value |
|-----------|-------|
| Total On-Chip Power | ~5.6 W |
| Dynamic Power | ~5.5 W |
| Device Static | ~0.1 W |
| Clock Frequency (Target) | 100 MHz (10 ns period) |
| Max Achievable Freq | ~200+ MHz (combinational only) |
| Critical Path | Control Unit → ALU → MUX → RF Write |
| Junction Temperature | ~35°C (Thermal Margin: ~50°C) |
| Setup Timing (WNS) | Unconstrained (no clock XDC) |

> **Note:** Power/timing confidence is Low due to missing XDC pin constraint file. Add IOSTANDARD, LOC, and CONFIG_VOLTAGE constraints to improve accuracy and enable bitstream generation.

---

## Implementation Timeline

| Stage | Timestamp | Status |
|-------|-----------|--------|
| Synthesis (synth_design) | 6/23/26 — 3:37 PM | ✅ |
| Opt + Place + Route (impl_1) | 6/23/26 — 3:39 PM | ✅ |
| All Stages | Completed successfully | ✅ |

---

## Technologies

| Tool | Purpose |
|------|---------|
| Verilog HDL | Hardware description language |
| Xilinx Vivado | Synthesis, simulation, implementation |
| ModelSim | Waveform simulation (alternative) |
| Git + GitHub | Version control |

---

## How to Run

```bash
# Clone the repo
git clone https://github.com/AryanASingh/16-bit-risc-processor-project.git

# In Vivado:
# Add all src/*.v files as Design Sources
# Add src/risc_top_tb.v as Simulation Source
# Run Behavioral Simulation → run 100ns

# OR using Icarus Verilog (free)
iverilog -o risc_sim src/*.v
vvp risc_sim
```

---

## Future Improvements

- Add branch instructions (BEQ, BNE) + PC update logic
- Extend pipeline to 4-stage (Fetch/Decode/Execute/WB)
- Implement hazard detection and forwarding unit
- Add XDC constraints for FPGA bitstream generation
- Expand ALU: multiply, shift, compare operations
- Deploy on Basys3 / Nexys A7 with LED output verification

---

## Author

**Aryan Singh**  
Electronics & Communication Engineering  
Maulana Azad National Institute of Technology, Bhopal  
TechnGlobal Industrial Training Program | May–June 2026

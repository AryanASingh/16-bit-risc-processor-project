`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.06.2026 09:50:09
// Design Name: 
// Module Name: risc_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module risc_top(
    input clk,
    input rst
);
    // Fetch Stage Wires
    wire [15:0] pc;
    wire [15:0] instruction;

    // ================== PIPELINE REGISTERS (IF/EX Stage) ==================
    reg [15:0] IF_EX_instruction;
    reg [15:0] IF_EX_pc;

    // Decode execution bits from the pipeline register
    wire [3:0] opcode        = IF_EX_instruction[15:12];
    wire [2:0] rd            = IF_EX_instruction[11:9];
    wire [2:0] rs1           = IF_EX_instruction[8:6];
    
    // FIX 1: Dynamic decoding of the second source register.
    // If it's a STORE opcode (4'b0101), the data to store comes from 'rd' (bits 11:9).
    // Otherwise, for R-type instructions, it comes from bits [5:3].
    wire [2:0] rs2           = (opcode == 4'b0101) ? rd : IF_EX_instruction[5:3]; 
    
    wire [15:0] sign_ext_imm = {{10{IF_EX_instruction[5]}}, IF_EX_instruction[5:0]};

    // Interconnect Signals
    wire reg_write, mem_to_reg, mem_read, mem_write, alu_src;
    wire [2:0] alu_op;
    wire [15:0] read_data1, read_data2;
    wire [15:0] alu_b_mux;
    wire [15:0] alu_result;
    wire alu_zero;
    wire [15:0] mem_read_data;
    wire [15:0] write_back_data;

    // ------------------ 1. FETCH STAGE ------------------
    program_counter PC_Unit (
        .clk(clk),
        .rst(rst),
        .pc(pc)
    );

    instruction_memory IM_Unit (
        .addr(pc),
        .instruction(instruction)
    );

    // Synchronous Pipeline Register Driver
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            IF_EX_instruction <= 16'h0000;
            IF_EX_pc          <= 16'h0000;
        end else begin
            IF_EX_instruction <= instruction;
            IF_EX_pc          <= pc;
        end
    end

    // ------------------ 2. EXECUTE / WRITEBACK STAGE ------------------
    control_unit CU_Unit (
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_to_reg(mem_to_reg),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .alu_op(alu_op)
    );

    register_file RF_Unit (
        .clk(clk),
        .rst(rst),
        .reg_write(reg_write),
        .read_reg1(rs1),
        .read_reg2(rs2),
        .write_reg(rd),           
        .write_data(write_back_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // ALU structural source selector
    assign alu_b_mux = (alu_src) ? sign_ext_imm : read_data2;

    alu ALU_Unit (
        .a(read_data1),
        .b(alu_b_mux),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(alu_zero)
    );

    data_memory DM_Unit (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .addr(alu_result),
        .write_data(read_data2), // Because of FIX 1, this now correctly holds register data for STORE
        .read_data(mem_read_data)
    );

    // Memory bypass assignment routing
    assign write_back_data = (mem_to_reg) ? mem_read_data : alu_result;

endmodule

`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.06.2026 09:48:36
// Design Name: 
// Module Name: control_unit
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



module control_unit(
    input [3:0] opcode,
    output reg reg_write,
    output reg mem_to_reg,
    output reg mem_read,
    output reg mem_write,
    output reg alu_src,
    output reg [2:0] alu_op
);
    always @(*) begin
        // Safe Default Values
        reg_write  = 1'b0;
        mem_to_reg = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        alu_src    = 1'b0;
        alu_op     = 3'b000;

        case (opcode)
            4'b0000: begin // ADD
                reg_write = 1'b1;
                alu_op    = 3'b000;
            end
            4'b0001: begin // SUB
                reg_write = 1'b1;
                alu_op    = 3'b001;
            end
            4'b0010: begin // AND
                reg_write = 1'b1;
                alu_op    = 3'b010;
            end
            4'b0011: begin // OR
                reg_write = 1'b1;
                alu_op    = 3'b011;
            end
            4'b0100: begin // LOAD
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_to_reg = 1'b1;
                mem_read   = 1'b1;
                alu_op     = 3'b000;
            end
            4'b0101: begin // STORE
                mem_write  = 1'b1;
                alu_src    = 1'b1;
                alu_op     = 3'b000;
            end
            default: ;
        endcase
    end
endmodule
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.06.2026 09:47:58
// Design Name: 
// Module Name: register_file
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


module register_file(
    input clk,
    input rst,
    input reg_write,
    input [2:0] read_reg1,
    input [2:0] read_reg2,
    input [2:0] write_reg,
    input [15:0] write_data,
    output [15:0] read_data1,
    output [15:0] read_data2
);
    reg [15:0] rf [0:7];
    integer i;

    // R0 is constant 0
    assign read_data1 = (read_reg1 == 3'b000) ? 16'h0000 : rf[read_reg1];
    assign read_data2 = (read_reg2 == 3'b000) ? 16'h0000 : rf[read_reg2];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                rf[i] <= 16'h0000;
        end else if (reg_write && (write_reg != 3'b000)) begin
            rf[write_reg] <= write_data;
        end
    end
endmodule

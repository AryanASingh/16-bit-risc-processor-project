`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.06.2026 09:46:24
// Design Name: 
// Module Name: program_counter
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

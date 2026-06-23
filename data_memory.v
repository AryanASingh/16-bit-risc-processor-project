`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.06.2026 09:49:36
// Design Name: 
// Module Name: data_memory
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


module data_memory(
    input clk,
    input mem_read,
    input mem_write,
    input [15:0] addr,
    input [15:0] write_data,
    output [15:0] read_data
);
    reg [15:0] ram [0:63];

    initial begin
        ram[16] = 16'h0025; // Pre-loaded value 37
        ram[17] = 16'h0013; // Pre-loaded value 19
    end

    assign read_data = (mem_read) ? ram[addr[5:0]] : 16'h0000;

    always @(posedge clk) begin
        if (mem_write)
            ram[addr[5:0]] <= write_data;
    end
endmodule

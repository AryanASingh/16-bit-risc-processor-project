`timescale 1ns / 1ps
module instruction_memory(
    input [15:0] addr,
    output [15:0] instruction
);
    reg [15:0] rom [0:63]; // 64 words of instruction storage

    initial begin
        // 1. LOAD R1, 0x10 (Opcode: 0100, Rd: 001, Rs: 000, Imm: 010000)
        rom[0] = 16'h4210; 
        // 2. LOAD R2, 0x11 (Opcode: 0100, Rd: 010, Rs: 000, Imm: 010001)
        rom[1] = 16'h4411;
        // 3. ADD R3, R1, R2 (Opcode: 0000, Rd: 011, Rs1: 001, Rs2: 010, Unused: 000)
        rom[2] = 16'h0650;
        // 4. STORE R3, 0x12 (Opcode: 0101, Rd: 011, Rs: 000, Imm: 010010)
        rom[3] = 16'h5612;
        
        // BUG FIX: Changed from 16'h2450 to 16'h2850 to write to Rd = R4 (3'b100)
        // 5. AND R4, R1, R2 (Opcode: 0010, Rd: 100, Rs1: 001, Rs2: 010, Unused: 000)
        rom[4] = 16'h2850;
        
        // Clear remaining space
        rom[5] = 16'h0000;
    end

    assign instruction = (addr[5:0] > 5) ? 16'h0000 : rom[addr[5:0]];
endmodule 
   

`timescale 1ns / 1ps

module risc_top_tb;

    // Inputs to the Top Level Module
    reg clk;
    reg rst;

    // =========================================================================
    // HIERARCHICAL PROBES FOR FULL COMPONENT VISIBILITY
    // =========================================================================
    // 1. Fetch Stage Components
    wire [15:0] tb_pc                  = uut.pc;
    wire [15:0] tb_raw_instruction     = uut.instruction;

    // 2. 2-Stage Pipeline Interstage Latches
    wire [15:0] tb_pipe_ex_instruction = uut.IF_EX_instruction;
    wire [15:0] tb_pipe_ex_pc          = uut.IF_EX_pc;

    // 3. Control Unit Decoded Signals
    wire [3:0]  tb_opcode              = uut.opcode;
    wire        tb_reg_write           = uut.reg_write;
    wire        tb_mem_read            = uut.mem_read;
    wire        tb_mem_write           = uut.mem_write;
    wire [2:0]  tb_alu_op              = uut.alu_op;

    // 4. Register File Signals & State Monitored
    wire [2:0]  tb_rs1                 = uut.rs1;
    wire [2:0]  tb_rs2                 = uut.rs2;
    wire [2:0]  tb_rd                  = uut.rd;
    wire [15:0] tb_reg_data1           = uut.read_data1;
    wire [15:0] tb_reg_data2           = uut.read_data2;
    wire [15:0] tb_write_back_data     = uut.write_back_data;

    // Register File array tracking inside RF_Unit
    wire [15:0] tb_rf_r1               = uut.RF_Unit.rf[1]; // Track R1
    wire [15:0] tb_rf_r2               = uut.RF_Unit.rf[2]; // Track R2
    wire [15:0] tb_rf_r3               = uut.RF_Unit.rf[3]; // Track R3
    wire [15:0] tb_rf_r4               = uut.RF_Unit.rf[4]; // Track R4

    // 5. ALU Calculations Interconnects
    wire [15:0] tb_alu_a               = uut.read_data1;
    wire [15:0] tb_alu_b               = uut.alu_b_mux;
    wire [15:0] tb_alu_result          = uut.alu_result;

    // 6. Data Memory Interconnects
    wire [15:0] tb_mem_read_data       = uut.mem_read_data;
    wire [15:0] tb_ram_at_0x12         = uut.DM_Unit.ram[18]; // Track RAM location 0x12 (index 18)

    // =========================================================================
    // DEVICE UNDER TEST (DUT) INSTANTIATION
    // =========================================================================
    risc_top uut (
        .clk(clk),
        .rst(rst)
    );

    // =========================================================================
    // CLOCK GENERATION SYSTEM (100 MHz clock frequency)
    // =========================================================================
    always begin
        #5 clk = ~clk;
    end

    // =========================================================================
    // STIMULUS GENERATION & EVALUATION LOGIC
    // =========================================================================
    initial begin
        // Initialize Inputs
        clk = 0;
        rst = 1;

        // Apply Reset for 2 full clock cycles
        #20;
        rst = 0;
        
        $display("------------------------------------------------------------------------");
        $display("   STARTING SIMULATION FOR 16-BIT 2-STAGE PIPELINED PROCESSOR  ");
        $display("------------------------------------------------------------------------");

        // Monitor real-time computational flow during execution
        $monitor("Time=%0t ns | PC=%h | Pipe_EX_Inst=%h | Opcode=%b | ALU_Res=%h | R1=%d R2=%d R3=%d R4=%d | RAM[0x12]=%d", 
                 $time, tb_pc, tb_pipe_ex_instruction, tb_opcode, tb_alu_result, 
                 tb_rf_r1, tb_rf_r2, tb_rf_r3, tb_rf_r4, tb_ram_at_0x12);

        // Run simulation cycles to trace implementation through the pipeline [cite: 325-328]
        // Cycle 1: Fetch Inst 1 (LOAD R1, 0x10)
        // Cycle 2: Execute Inst 1 | Fetch Inst 2 (LOAD R2, 0x11)
        // Cycle 3: Execute Inst 2 | Fetch Inst 3 (ADD R3, R1, R2)
        // Cycle 4: Execute Inst 3 | Fetch Inst 4 (STORE R3, 0x12)
        // Cycle 5: Execute Inst 4 | Fetch Inst 5 (AND R4, R1, R2)
        // Cycle 6: Execute Inst 5
        #80; 

        // =========================================================================
        // FINAL VERIFICATION & CHECKPOINTING
        // =========================================================================
        $display("------------------------------------------------------------------------");
        $display("Executing Post-Program Assertions and Hardware Register Verifications:");
        $display("------------------------------------------------------------------------");
        
        // Check if data was loaded correctly from RAM memory initialization banks
        if (tb_rf_r1 == 16'h0025) 
            $display("[PASS] LOAD Instruction 1 Successful: Register R1 updated with 0x0025 (37)");
        else 
            $display("[FAIL] LOAD Instruction 1 Failed: R1 value is %h", tb_rf_r1);

        if (tb_rf_r2 == 16'h0013) 
            $display("[PASS] LOAD Instruction 2 Successful: Register R2 updated with 0x0013 (19)");
        else 
            $display("[FAIL] LOAD Instruction 2 Failed: R2 value is %h", tb_rf_r2);

        // Check if addition calculation matched constraints (37 + 19 = 56 / 0x0038)
        if (tb_rf_r3 == 16'h0038) 
            $display("[PASS] ADD Instruction Successful: Register R3 updated with 0x0038 (56)");
        else 
            $display("[FAIL] ADD Instruction Failed: R3 value is %h", tb_rf_r3);

        // Check if store execution correctly flushed data out to RAM address 0x12
        if (tb_ram_at_0x12 == 16'h0038) 
            $display("[PASS] STORE Instruction Successful: RAM Address 0x12 correctly holds 0x0038 (56)");
        else 
            $display("[FAIL] STORE Instruction Failed: RAM[0x12] value is %h", tb_ram_at_0x12);

        // Check if logical bitwise AND works (37 & 19 -> 100101 & 010011 = 000001 / 1)
        if (tb_rf_r4 == 16'h0001) 
            $display("[PASS] AND Instruction Successful: Register R4 updated with 0x0001 (1)");
        else 
            $display("[FAIL] AND Instruction Failed: R4 value is %h", tb_rf_r4);

        $display("------------------------------------------------------------------------");
        $display("   SIMULATION COMPLETION LOGGED SUCCESSFUL");
        $display("------------------------------------------------------------------------");
        $finish;
    end

endmodule

module instruction_memory(address, instruction);
    input wire [7:0] address; // 8-bit address input
    output reg [24:0] instruction; // 25-bit instruction output

    reg [24:0] memory [0:255]; // 256 words of 25 bits each

    initial begin
        // SIMD demo: pack two 8-bit values into each 16-bit register and
        // process both lanes simultaneously with VADD / VSUB.
        //
        // R0 = {8'd50, 8'd100} = 0x3264  (two pixel brightness values)
        // R1 = {8'd10, 8'd20}  = 0x0A14  (two adjustments)
        //
        // After VADD R0,R1 : R0 = {60, 120} = 0x3C78  -- both lanes added at once
        // After VSUB R0,R1 : R0 = {50, 100} = 0x3264  -- both lanes subtracted at once
        //
        // Instruction encoding (24-bit):
        //   [23:20] opcode  [19:16] Rx  [15:12] Ry  [15:0] immediate (LDI only)
        //
        // Opcodes: LDI=0001  VADD=1110  VSUB=1111  STORE=1001  JMP=1010

        // memory[0] = 24'h103264; // LDI  R0, 0x3264  -> R0 = {50, 100}
        // memory[1] = 24'h110A14; // LDI  R1, 0x0A14  -> R1 = {10,  20}
        // memory[2] = 24'hE01000; // VADD R0, R1      -> R0 = {60, 120}  (2 adds, 1 instruction)
        // memory[3] = 24'h900000; // STORE R0, 0x00   -> mem[0] = 0x3C78
        // memory[4] = 24'hF01000; // VSUB R0, R1      -> R0 = {50, 100}  (2 subs, 1 instruction)
        // memory[5] = 24'h900001; // STORE R0, 0x01   -> mem[1] = 0x3264
        // memory[6] = 24'hA00000; // JMP  0           -> loop back to start

        memory[0] = 25'h0100003; // LDI  R0, 0x0003  -> R0 = 3
        memory[1] = 25'h0110004; // LDI  R1, 0x0004  -> R1 = 4
        memory[2] = 25'h0120005; // LDI  R2, 0x0005  -> R2 = 5
        memory[3] = 25'h0512000; // MUL  R1, R2      -> R1 = 20 (4*5)
        memory[4] = 25'h0312000; // ADD  R1, R2      -> R1 = 25 (5+20)
        memory[5] = 25'h0910000; // STORE R1, 0   -> mem[0] = 25
        memory[6] = 25'h0110008; // LDI  R1, 0x0008  -> R1 = 8
        memory[7] = 25'h0412000; // SUB  R1, R2      -> R1 = 3 (8-5)
        memory[8] = 25'h0221000; // MOV R2, R1      -> R2 = 3
        memory[9] = 25'h0820000; // LOAD R2, 0   -> R2 = 25 (load from mem[0])
        memory[10] = 25'h0700000; // DEC R0          -> R0 = 2
        memory[11] = 25'h0c0000a; // JNZ R0, 0x000A  -> if R0 != 0 jump to address 10 (loop until R0=0)
        memory[12] = 25'h0110101; // LDI  R1, 0x0101  -> R1 = {1,1}
        memory[13] = 25'h0120202; // LDI  R2, 0x0202  -> R2 = {2,2}
        memory[14] = 25'h0E01000; // VADD R0, R1
        memory[15] = 25'h0F21000; // VSUB R2, R1
        memory[16] = 25'h0a0000e; // JMP  0x000e     -> jump to address 14
        // memory[0] = 25'h0a00006; // JMP 6
        // memory[1] = 25'h1000000; // PUSH R0
        // memory[2] = 25'h1010000; // PUSH R1
        // memory[3] = 25'h1100000; // POP R0
        // memory[4] = 25'h1110000; // POP R1
        // memory[5] = 25'h1300000; // RET
        // memory[6] = 25'h0100001; // LDI R0, 1
        // memory[7] = 25'h0110002; // LDI R1, 2
        // memory[8] = 25'h0120003; // LDI R2, 3
        // memory[9] = 25'h1200001; // CALL 1
    end

    always @(*) begin
        instruction = memory[address]; // Output the instruction at the given address
    end

endmodule
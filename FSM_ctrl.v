module FSM_ctrl(clk, reset, instruction, current_state, opcode, G_tri_en, r0_tri_en, r1_tri_en, r2_tri_en, A_en, G_en, r0_en, r1_en, r2_en, ALU_ctrl, const_en, const_val, mem_read, mem_write, address, ir_en, pc_inc, pc_load, pc_load_value, status_en, zero_flag, negative_flag, sp, sp_en, sp_dec, sp_inc, pc, data_memory, imm_en);
    input wire clk;
    input wire reset;
    input wire [24:0] instruction;
    input wire [5:0] current_state;
    input wire [4:0] opcode;
    output reg G_tri_en;
    output reg r0_tri_en, r1_tri_en, r2_tri_en;
    output reg A_en;
    output reg G_en;
    output reg r0_en, r1_en, r2_en;
    output reg [2:0] ALU_ctrl;
    // Constant-driver outputs: lets FSM put 1 (INC/DEC) or pc (CALL) on the bus.
    // The old `bus` output was dangling because FSM.v never declared a 16-bit wire for it.
    output reg        const_en;
    output reg [15:0] const_val;
    output reg mem_read;
    output reg mem_write;
    output reg [7:0] address;
    output reg ir_en;
    output reg pc_inc;
    output reg pc_load;
    output reg [7:0] pc_load_value;
    output reg status_en;
    input wire zero_flag;
    input wire negative_flag;
    input wire [7:0] sp;
    input wire [7:0] pc;
    output reg sp_en;
    output reg sp_dec;
    output reg sp_inc;
    output reg imm_en;
    input wire [16:0] data_memory; // Input from data memory to retrieve return address during RET instruction
    reg [15:0] D; // Internal register to hold the value to be loaded onto the bus

    always @(*) begin
        // Default values for control signals
        G_tri_en = 0;
        r0_tri_en = 0;
        r1_tri_en = 0;
        r2_tri_en = 0;
        A_en = 0;
        G_en = 0;
        r0_en = 0;
        r1_en = 0;
        r2_en = 0;
        D = 16'b0; // Default value for D
        const_en = 0;
        const_val = 16'b0;
        ALU_ctrl = 3'b000;
        mem_read = 0;
        mem_write = 0;
        address = 8'b0; // Default address
        ir_en = 0;
        pc_inc = 0;
        status_en = 0;
        pc_load = 0;
        pc_load_value = 8'b0; // Default value when loading PC
        sp_en = 0;
        sp_dec = 0;
        sp_inc = 0;
        imm_en = 0; // Default to not driving immediate value onto the bus

        case (current_state)
            6'b000000: begin
                ir_en = 1; // Fetch the next instruction from memory
            end
            6'b000001: begin
                // Decode state: wait for new instruction to settle before executing
            end 
            6'b000010: begin // LDI Rx, D
                if (opcode == 5'b00001) begin
                    imm_en = 1; // Drive the immediate value onto the bus (imm_en default is 0)
                end
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                pc_inc = 1;
            end
            6'b000011: begin // MOV Rx, Ry
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0; 
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                r0_tri_en = (instruction[15:12] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[15:12] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[15:12] == 4'b0010) ? 1 : 0;
                pc_inc = 1;
            end 
            6'b000100: begin // ADD Rx, Ry [1]
                r0_tri_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                A_en = 1; // Enable A to store the value from the register
            end 
            6'b000101: begin // ADD Rx, Ry [2]
                r0_tri_en = (instruction[15:12] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[15:12] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[15:12] == 4'b0010) ? 1 : 0;
                ALU_ctrl = 3'b000; // Set ALU control for addition
                status_en = 1; // Enable status register to update flags based on ALU result
                G_en = 1; // Enable G to store the result of the ALU operation
            end
            6'b000110: begin // ADD Rx, Ry [3]
                G_tri_en = 1; // Enable G to output the result onto the bus
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0; 
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                pc_inc = 1;
            end
            6'b000111: begin // SUB Rx, Ry [1]
                r0_tri_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                A_en = 1; // Enable A to store the value from the register
            end 
            6'b001000: begin // SUB Rx, Ry [2]
                r0_tri_en = (instruction[15:12] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[15:12] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[15:12] == 4'b0010) ? 1 : 0;
                ALU_ctrl = 3'b001; // Set ALU control for subtraction
                status_en = 1; // Enable status register to update flags based on ALU result
                G_en = 1; // Enable G to store the result of the ALU operation
            end
            6'b001001: begin // SUB Rx, Ry [3]
                G_tri_en = 1; // Enable G to output the result onto the bus
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0; 
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                pc_inc = 1;
            end
            6'b001010: begin // MUL Rx, Ry [1]
                r0_tri_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                A_en = 1; // Enable A to store the value from the register
            end
            6'b001011: begin // MUL Rx, Ry [2]
                r0_tri_en = (instruction[15:12] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[15:12] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[15:12] == 4'b0010) ? 1 : 0;
                ALU_ctrl = 3'b010; // Set ALU control for multiplication
                status_en = 1; // Enable status register to update flags based on ALU result
                G_en = 1; // Enable G to store the result of the ALU operation
            end
            6'b001100: begin // MUL Rx, Ry [3]
                G_tri_en = 1; // Enable G to output the result onto the bus
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0; 
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                pc_inc = 1;
            end
            6'b001101: begin // INC Rx [1]
                r0_tri_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                A_en = 1; // Enable A to store the value from the register
            end
            6'b001110: begin // INC Rx [2]
                const_val = 16'd1;   // drive constant 1 onto the bus
                const_en  = 1;
                ALU_ctrl = 3'b000;   // ADD
                G_en = 1;
                status_en = 1;
            end
            6'b001111: begin // INC Rx [3]
                G_tri_en = 1; // Enable G to output the result onto the bus
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0; 
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                pc_inc = 1;
            end
            6'b010000: begin // DEC Rx [1]
                r0_tri_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                A_en = 1; // Enable A to store the value from the register
            end
            6'b010001: begin // DEC Rx [2]
                const_val = 16'd1;   // drive constant 1 onto the bus
                const_en  = 1;
                ALU_ctrl = 3'b001;   // SUB
                status_en = 1;
                G_en = 1;
            end
            6'b010010: begin // DEC Rx [3]
                G_tri_en = 1; // Enable G to output the result onto the bus
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0; 
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                pc_inc = 1;
            end
            6'b010011: begin // NOP - No control signals active
                pc_inc = 1;
            end
            6'b010100: begin // LOAD Rx, addr
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                address = instruction[7:0];
                mem_read = 1; // Enable memory read
                pc_inc = 1;
            end 
            6'b010101: begin // STORE
                r0_tri_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                address = instruction[7:0];
                mem_write = 1; // Enable memory write
                pc_inc = 1;
            end
            6'b010110: begin //JMP state
                pc_load = 1; // Enable loading a new value into the PC
                pc_load_value = instruction[7:0]; // Load the target address from the instruction
            end
            6'b010111: begin // JZ state
                if (zero_flag) begin
                    pc_load = 1; // Enable loading a new value into the PC
                    pc_load_value = instruction[7:0]; // Load the target address from the instruction
                end else begin
                    pc_inc = 1; // If zero flag is not set, just increment the PC to skip the jump
                end
            end
            6'b011000: begin // JNZ state
                if (~zero_flag) begin
                    pc_load = 1; // Enable loading a new value into the PC
                    pc_load_value = instruction[7:0]; // Load the target address from the instruction
                end else begin
                    pc_inc = 1; // If zero flag is set, just increment the PC to skip the jump
                end
            end
            6'b011001: begin // JN state
                if (negative_flag) begin
                    pc_load = 1; // Enable loading a new value into the PC
                    pc_load_value = instruction[7:0]; // Load the target address from the instruction
                end else begin
                    pc_inc = 1; // If negative flag is not set, just increment the PC to skip the jump
                end
            end
            6'b011010: begin // VADD Rx, Ry [1] - load Rx into A
                r0_tri_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                A_en = 1;
            end
            6'b011011: begin // VADD Rx, Ry [2] - packed add both 8-bit lanes
                r0_tri_en = (instruction[15:12] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[15:12] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[15:12] == 4'b0010) ? 1 : 0;
                ALU_ctrl = 3'b011;
                status_en = 1;
                G_en = 1;
            end
            6'b011100: begin // VADD Rx, Ry [3] - write result back to Rx
                G_tri_en = 1;
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                pc_inc = 1;
            end
            6'b011101: begin // VSUB Rx, Ry [1] - load Rx into A
                r0_tri_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                A_en = 1;
            end
            6'b011110: begin // VSUB Rx, Ry [2] - packed subtract both 8-bit lanes
                r0_tri_en = (instruction[15:12] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[15:12] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[15:12] == 4'b0010) ? 1 : 0;
                ALU_ctrl = 3'b100;
                status_en = 1;
                G_en = 1;
            end
            6'b011111: begin // VSUB Rx, Ry [3] - write result back to Rx
                G_tri_en = 1;
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                pc_inc = 1;
            end
            6'b100000: begin // PUSH state
                address = sp;
                r0_tri_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_tri_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_tri_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                mem_write = 1; // Enable memory write to push value onto stack
                sp_dec = 1; // Decrement stack pointer to point to the next empty slot
                pc_inc = 1;
            end
            6'b100001: begin // POP state
                sp_inc = 1; // Increment stack pointer to point to the next occupied slot
                address = sp+1;
                r0_en = (instruction[19:16] == 4'b0000) ? 1 : 0;
                r1_en = (instruction[19:16] == 4'b0001) ? 1 : 0;
                r2_en = (instruction[19:16] == 4'b0010) ? 1 : 0;
                mem_read = 1; // Enable memory read to pop value from stack
                pc_inc = 1;
            end
            6'b100010: begin // CALL state
                address = sp;
                const_val = {8'b0, pc};   // push current PC onto the stack via bus mux
                const_en  = 1;
                mem_write = 1;
                sp_dec = 1;
                pc_load = 1;
                pc_load_value = instruction[7:0];
            end
            6'b100011: begin // RET state
                sp_inc = 1; // Increment stack pointer to point to the return address
                address = sp+1;
                mem_read = 1; // Enable memory read to get return address from stack
                pc_load = 1; // Load the return address into the PC to jump back to the caller
                pc_load_value = data_memory[7:0]+1; // Assuming return address is 8 bits and stored in the lower byte of the bus
            end
            default: ; // No control signals active for undefined states
        endcase
    end
endmodule
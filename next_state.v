module next_state(clk, reset, current_state, opcode, next, step);

    input clk;
    input reset;
    input step;
    input [5:0] current_state;
    input [4:0] opcode;
    output reg [5:0] next;

    always @(*) begin
        case (current_state)
            6'b000000: begin
                if (step) begin
                    next = 6'b000001; // Fetch state always moves to decode next
                end else begin
                    next = 6'b000000; // stay at fetch waiting for step (prevents latch inference)
                end
            end
            6'b000001: begin
                case (opcode)
                    5'b00000: next = 6'b010011; // NOP
                    5'b00001: next = 6'b000010; // LDI Rx, D
                    5'b00010: next = 6'b000011; // MOV Rx, Ry
                    5'b00011: next = 6'b000100; // ADD Rx, Ry
                    5'b00100: next = 6'b000111; // SUB Rx, Ry
                    5'b00101: next = 6'b001010; // MUL Rx, Ry
                    5'b00110: next = 6'b001101; // INC Rx
                    5'b00111: next = 6'b010000; // DEC Rx
                    5'b01000: next = 6'b010100; // LOAD Rx, addr
                    5'b01001: next = 6'b010101; // STORE Rx, addr
                    5'b01010: next = 6'b010110; // JMP addr
                    5'b01011: next = 6'b010111; // JZ addr
                    5'b01100: next = 6'b011000; // JNZ addr
                    5'b01101: next = 6'b011001; // JN addr
                    5'b01110: next = 6'b011010; // VADD Rx, Ry
                    5'b01111: next = 6'b011101; // VSUB Rx, Ry
                    5'b10000: next = 6'b100000; // PUSH Rx
                    5'b10001: next = 6'b100001; // POP Rx
                    5'b10010: next = 6'b100010; // CALL addr
                    5'b10011: next = 6'b100011; // RET
                    default: next = 6'b000000; // Default case
                endcase
            end
            6'b000010: next = 6'b000000; 
            6'b000011: next = 6'b000000; 
            6'b000100: next = 6'b000101; 
            6'b000101: next = 6'b000110; 
            6'b000110: next = 6'b000000;
            6'b000111: next = 6'b001000;
            6'b001000: next = 6'b001001;
            6'b001001: next = 6'b000000;
            6'b001010: next = 6'b001011;
            6'b001011: next = 6'b001100;
            6'b001100: next = 6'b000000;
            6'b001101: next = 6'b001110;
            6'b001110: next = 6'b001111;
            6'b001111: next = 6'b000000;
            6'b010000: next = 6'b010001;
            6'b010001: next = 6'b010010;
            6'b010010: next = 6'b000000;
            6'b010011: next = 6'b000000;
            6'b010100: next = 6'b000000;
            6'b010101: next = 6'b000000;
            6'b010110: next = 6'b000000;
            6'b010111: next = 6'b000000;
            6'b011000: next = 6'b000000;
            6'b011001: next = 6'b000000;
            6'b011010: next = 6'b011011; // VADD [1] -> [2]
            6'b011011: next = 6'b011100; // VADD [2] -> [3]
            6'b011100: next = 6'b000000; // VADD [3] -> fetch
            6'b011101: next = 6'b011110; // VSUB [1] -> [2]
            6'b011110: next = 6'b011111; // VSUB [2] -> [3]
            6'b011111: next = 6'b000000; // VSUB [3] -> fetch
            6'b100000: next = 6'b000000; 
            6'b100001: next = 6'b000000; 
            6'b100010: next = 6'b000000;
            6'b100011: next = 6'b000000;
            default: next = 6'b000000; // Default case
        endcase
    end

endmodule 
module ALU(a, b, ctrl, result);

    input [15:0] a;
    input [15:0] b;
    input [2:0] ctrl;
    output reg [15:0] result;

    always @(*) begin
        case (ctrl)
            3'b000: result = a + b;                              // ADD
            3'b001: result = a - b;                              // SUB
            3'b010: result = a * b;                              // MUL
            3'b011: result = {a[15:8] + b[15:8], a[7:0] + b[7:0]}; // VADD packed
            3'b100: result = {a[15:8] - b[15:8], a[7:0] - b[7:0]}; // VSUB packed
            default: result = 16'b0;
        endcase
    end

endmodule
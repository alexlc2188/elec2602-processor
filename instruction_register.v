module instruction_register(clk, reset, ir_en, instruction_in, instruction_out);
    input wire clk;
    input wire reset;
    input wire ir_en;
    input wire [24:0] instruction_in;
    output reg [24:0] instruction_out;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            instruction_out <= 25'b0; // Clear the instruction register on reset
        end else if (ir_en) begin
            instruction_out <= instruction_in; // Load new instruction when enabled
        end
    end

endmodule 
module PC(clk, reset, pc_inc, pc_load, pc_load_value, pc_out);
    input wire clk;
    input wire reset;
    input wire pc_inc;
    input wire pc_load;
    input wire [7:0] pc_load_value; // 8-bit program counter to support up to 256 instructions
    output reg [7:0] pc_out;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc_out <= 8'b00000000; // Reset PC to 0
        end else if (pc_load) begin
            pc_out <= pc_load_value; // Load new PC value
        end else if (pc_inc) begin
            pc_out <= pc_out + 1; // Increment PC
        end
    end
endmodule
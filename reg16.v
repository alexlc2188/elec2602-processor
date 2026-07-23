module reg16(clk, reset, en, d, q);
    input wire clk;
    input wire reset;
    input wire en;          // write enable
    input wire [15:0] d;    // input
    output reg [15:0] q;    // output

always @(posedge clk or posedge reset) begin
    if (reset)
        q <= 16'b0;
    else if (en)
        q <= d;
end

endmodule
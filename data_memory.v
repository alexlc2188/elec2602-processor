module data_memory(clk, mem_read, mem_write, address, data_in, data_out, data_memory_out);
    input wire clk;
    input wire mem_read;
    input wire mem_write;
    input wire [7:0] address;
    input wire [15:0] data_in;
    output reg [15:0] data_out;
    output wire [16:0] data_memory_out;

    assign data_memory_out = memory[address]; // Output the current value at the addressed location for debugging/monitoring

    reg [15:0] memory [0:255]; // 256 words of 16 bits each

    always @(posedge clk) begin
        if (mem_write) begin
            memory[address] <= data_in; // Write data to memory
        end
    end

    always @(*) begin
        data_out = memory[address]; // always drive (no internal tristate on Cyclone V)
    end
endmodule
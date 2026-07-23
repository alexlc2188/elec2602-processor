module my_processor(clk, reset, step, r0_q, r1_q, r2_q);
    input clk, reset, step;
    wire [5:0] next;
    wire [4:0] opcode;
    reg  [15:0] bus;
	 wire [15:0] ALU_result;
    wire [15:0] A_q, G_q;
    output wire [15:0] r0_q, r1_q, r2_q;
    wire G_tri_en, r0_tri_en, r1_tri_en, r2_tri_en;
    wire A_en, G_en, r0_en, r1_en, r2_en;
    wire mem_read, mem_write;
    wire ir_en; 
    wire pc_inc, pc_load;
    wire status_en, zero_flag, negative_flag;
    wire [2:0] ALU_ctrl;
    wire [5:0] current_state;
    wire [7:0] pc, pc_load_value; // Program counter for instruction memory
    wire [7:0] sp; // Stack pointer for data memory access (if needed)
    wire sp_en, sp_dec, sp_inc; // Control signals for stack pointer operations
    wire imm_en;
    wire        const_en;
    wire [15:0] const_val;

    wire [16:0] data_mem_out; 

    wire [24:0] instruction; 
    wire [24:0] instruction_from_mem; // Instruction directly from memory to be loaded into the instruction register

    wire [7:0] address; // Address for data memory access

    assign opcode = instruction[24:20]; // Extract opcode from the instruction

    FSM finite_state_machine(
        .instruction(instruction),
        .opcode(opcode),
        .clk(clk),
        .reset(reset),
        .G_tri_en(G_tri_en),
        .r0_tri_en(r0_tri_en), 
        .r1_tri_en(r1_tri_en), 
        .r2_tri_en(r2_tri_en), 
        .A_en(A_en), 
        .G_en(G_en),
        .r0_en(r0_en), 
        .r1_en(r1_en), 
        .r2_en(r2_en),
        .ALU_ctrl(ALU_ctrl),
        .current_state(current_state),
        .next(next),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .ir_en(ir_en),
        .pc_inc(pc_inc),
        .pc_load(pc_load),
        .pc_load_value(pc_load_value),
        .status_en(status_en),
        .zero_flag(zero_flag),
        .negative_flag(negative_flag),
        .sp(sp),
        .sp_en(sp_en),
        .sp_dec(sp_dec),
        .sp_inc(sp_inc),
        .pc(pc),
        .data_mem_out(data_mem_out), // Connect data memory output to FSM for return address retrieval during RET instruction
        .step(step),
        .imm_en(imm_en),
        .const_en(const_en),
        .const_val(const_val)
    );

    reg16 A (.clk(clk), .reset(reset), .en(A_en), .d(bus), .q(A_q));
    reg16 G (.clk(clk), .reset(reset), .en(G_en), .d(ALU_result), .q(G_q));
    reg16 R0 (.clk(clk), .reset(reset), .en(r0_en), .d(bus), .q(r0_q));
    reg16 R1 (.clk(clk), .reset(reset), .en(r1_en), .d(bus), .q(r1_q));
    reg16 R2 (.clk(clk), .reset(reset), .en(r2_en), .d(bus), .q(r2_q));

    // tri16 G_tri (.en(G_tri_en), .in(G_q), .bus(bus));
    // tri16 R0_tri (.en(r0_tri_en), .in(r0_q), .bus(bus));
    // tri16 R1_tri (.en(r1_tri_en), .in(r1_q), .bus(bus));
    // tri16 R2_tri (.en(r2_tri_en), .in(r2_q), .bus(bus));
    // tri16 Imm_tri (.en(imm_en), .in(instruction[15:0]), .bus(bus));

    // Bus mux — explicit mux instead of internal tristate (unsupported on Cyclone V).
    // const_en lets FSM drive a constant onto the bus for INC (+1), DEC (-1), CALL (pc).
    always @(*) begin
        if      (imm_en)    bus = instruction[15:0]; // LDI immediate
        else if (const_en)  bus = const_val;          // INC/DEC/CALL constant
        else if (G_tri_en)  bus = G_q;
        else if (r0_tri_en) bus = r0_q;
        else if (r1_tri_en) bus = r1_q;
        else if (r2_tri_en) bus = r2_q;
        else if (mem_read)  bus = data_mem_out;       // LOAD / POP / RET
        else                bus = 16'b0;              // safe default (no internal tristate)
    end
    
    ALU alu(.a(A_q), .b(bus), .ctrl(ALU_ctrl), .result(ALU_result));

    data_memory data_mem(
        .clk(clk), 
        .mem_read(mem_read), 
        .mem_write(mem_write), 
        .address(address), 
        .data_in(bus),
        .data_memory_out(data_mem_out)
    );

    instruction_memory instr_mem(
        .address(pc), 
        .instruction(instruction_from_mem)
    );

    instruction_register instr_reg(
        .clk(clk), 
        .reset(reset), 
        .ir_en(ir_en),
        .instruction_in(instruction_from_mem), 
        .instruction_out(instruction)
    );

    PC program_counter(
        .clk(clk), 
        .reset(reset), 
        .pc_inc(pc_inc),
        .pc_load(pc_load),
        .pc_load_value(pc_load_value),
        .pc_out(pc)
    );

    status_register status_reg(
        .clk(clk),
        .reset(reset),
        .status_en(status_en), // Update status flags based on ALU result when G is enabled
        .ALU_result(ALU_result),
        .zero_flag(zero_flag), // Unused in this implementation, but can be connected to control logic if needed
        .negative_flag(negative_flag) // Unused in this implementation, but can be connected to control logic if needed
    );

    stack_pointer sp_reg(
        .clk(clk),
        .reset(reset),
        .sp_en(sp_en), // Enable loading a new value into the stack pointer
        .sp_dec(sp_dec), // Decrement stack pointer for push operations
        .sp_inc(sp_inc), // Increment stack pointer for pop operations
        .sp_load_value(bus[7:0]), // Load value from bus when sp_en is high
        .sp_out(sp) // Output current stack pointer value
    );

endmodule
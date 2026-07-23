module FSM(clk, reset, instruction, opcode, G_tri_en, r0_tri_en, r1_tri_en, r2_tri_en, A_en, G_en, r0_en, r1_en, r2_en, ALU_ctrl, current_state, next, mem_read, mem_write, address, ir_en, pc_inc, pc_load, pc_load_value, status_en, zero_flag, negative_flag, sp, sp_en, sp_dec, sp_inc, pc, data_mem_out, step, imm_en, const_en, const_val);

    input clk;
    input reset;
    input [24:0] instruction;
    input [4:0] opcode;
    output wire G_tri_en;
    output wire r0_tri_en, r1_tri_en, r2_tri_en;
    output wire A_en;
    output wire G_en;
    output wire r0_en, r1_en, r2_en;
    output wire [2:0] ALU_ctrl;
    output wire mem_read;
    output wire mem_write;
    output wire [7:0] address;
    output wire ir_en;
    output wire pc_inc;
    output wire pc_load;
    output wire [7:0] pc_load_value;
    output wire status_en;
    input wire zero_flag;
    input wire negative_flag;
    input wire [7:0] sp;
    input wire [7:0] pc;
    output wire sp_en;
    output wire sp_dec;
    output wire sp_inc;
    output reg [5:0] current_state;
    output wire [5:0] next;
    input wire [16:0] data_mem_out; // Output from data memory for FSM to use during RET instruction
    input wire step;
    output wire imm_en;
    output wire        const_en;
    output wire [15:0] const_val;

    FSM_ctrl reg_ctrl_sigs(
        .clk(clk),
        .reset(reset),
        .instruction(instruction),
        .current_state(current_state),
        .opcode(opcode),
        .r0_tri_en(r0_tri_en),
        .r1_tri_en(r1_tri_en),
        .r2_tri_en(r2_tri_en),
        .A_en(A_en),
        .G_en(G_en),
        .r0_en(r0_en),
        .r1_en(r1_en),
        .r2_en(r2_en),
        .ALU_ctrl(ALU_ctrl),
        .const_en(const_en),
        .const_val(const_val),
        .G_tri_en(G_tri_en),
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
        .data_memory(data_mem_out), // Connect data memory output to FSM for return address retrieval during RET instruction
        .imm_en(imm_en)
    );

    next_state new_case(
        .clk(clk),
        .reset(reset),
        .current_state(current_state),
        .opcode(opcode),
        .next(next),
        .step(step)
    );

    reg reset_hold;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            current_state <= 6'b000000;
            reset_hold <= 1'b1;
        end else if (reset_hold) begin
            current_state <= 6'b000000;
            reset_hold <= 1'b0;
        end else begin
            current_state <= next;
        end
    end
endmodule 
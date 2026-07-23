module de1_soc_top(
    input CLOCK_50,
    input  [3:0] KEY, // active low
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);

    // Reset and button signals (invert active low)
    wire reset   = ~KEY[3];  // KEY[3] = reset
    wire step_raw = ~KEY[0]; // KEY[0] = step
    wire sel_raw  = ~KEY[1]; // KEY[1] = cycle register display

    // Debounce both buttons
    wire step_pulse, sel_pulse;

    button_debounce step_db(
        .clk(CLOCK_50), .reset(reset),
        .btn_in(step_raw), .pulse_out(step_pulse)
    );

    button_debounce sel_db(
        .clk(CLOCK_50), .reset(reset),
        .btn_in(sel_raw), .pulse_out(sel_pulse)
    );

    // Register select (cycles 0 → 1 → 2 → 0)
    reg [1:0] reg_sel;
    always @(posedge CLOCK_50 or posedge reset) begin
        if (reset)
            reg_sel <= 2'b00;
        else if (sel_pulse)
            reg_sel <= (reg_sel == 2'b10) ? 2'b00 : reg_sel + 2'b1;
    end

    // Processor
    wire [15:0] r0_out, r1_out, r2_out;

    my_processor proc(
        .clk   (CLOCK_50),
        .reset (reset),
        .step  (step_pulse),
        .r0_q(r0_out),
        .r1_q(r1_out),
        .r2_q(r2_out)
    );
	
    // Select which register to display
    reg [15:0] display_val;
    always @(*) begin
        case (reg_sel)
            2'b00:   display_val = r0_out;
            2'b01:   display_val = r1_out;
            2'b10:   display_val = r2_out;
            default: display_val = 16'b0;
        endcase
    end

	// 7-segment display: HEX3-HEX0 show 16-bit value 
	decoder_7seg h0(.code(display_val[3:0]),   .decoded_output(HEX0));
	decoder_7seg h1(.code(display_val[7:4]),   .decoded_output(HEX1));
	decoder_7seg h2(.code(display_val[11:8]),  .decoded_output(HEX2));
	decoder_7seg h3(.code(display_val[15:12]), .decoded_output(HEX3));

	// HEX4 shows register number (0, 1, or 2)
	decoder_7seg h4(.code({2'b00, reg_sel}),   .decoded_output(HEX4));

	// HEX5 shows "r" (hardcoded, no decoder needed)
	assign HEX5 = 7'b0101111;


    // LEDs show lower 10 bits
    assign LEDR = display_val[9:0];

endmodule
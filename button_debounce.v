module button_debounce(
    input  clk, reset,
    input  btn_in,        // raw active-high button signal (asynchronous)
    output reg pulse_out  // single clean pulse per press
);
    // Two-flop synchronizer — converts the async KEY input into the clk domain
    // safely. Without this, metastability on btn_in can flicker the comparison
    // below and reset the debounce counter mid-count, so presses get lost.
    reg btn_sync1, btn_sync2;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            btn_sync1 <= 1'b0;
            btn_sync2 <= 1'b0;
        end else begin
            btn_sync1 <= btn_in;
            btn_sync2 <= btn_sync1;
        end
    end

    reg [19:0] counter;
    reg btn_stable;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            counter    <= 20'd0;
            btn_stable <= 1'b0;
            pulse_out  <= 1'b0;
        end else begin
            pulse_out <= 1'b0; // default: no pulse

            if (btn_sync2 != btn_stable) begin
                // signal is changing — count until stable for ~20ms
                if (counter == 20'd999_999) begin
                    counter <= 20'd0;
                    // only pulse on press (low to high transition)
                    if (btn_sync2) pulse_out <= 1'b1;
                    btn_stable <= btn_sync2;
                end else begin
                    counter <= counter + 20'd1;
                end
            end else begin
                counter <= 20'd0; // reset counter if signal reverts
            end
        end
    end
endmodule
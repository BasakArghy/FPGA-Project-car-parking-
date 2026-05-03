// ============================================================
//  CLOCK DIVIDER
//  Synthesis : 100 MHz  ? 1 Hz  (COUNT = 99_999_999)
//  Simulation: 100 MHz  ? tick every 10 cycles (COUNT = 9)
//  Add `define SIMULATION to the testbench file to activate.
// ============================================================
module clock_divider(
    input  clk, reset,
    output tick_1hz
);
`ifdef SIMULATION
    reg [3:0] cnt;
    always @(posedge clk or posedge reset)
        if (reset) cnt <= 4'd0;
        else       cnt <= (cnt == 4'd9) ? 4'd0 : cnt + 4'd1;
    assign tick_1hz = (cnt == 4'd9);
`else
    reg [26:0] cnt;
    always @(posedge clk or posedge reset)
        if (reset) cnt <= 27'd0;
        else       cnt <= (cnt == 27'd99_999_999) ? 27'd0 : cnt + 27'd1;
    assign tick_1hz = (cnt == 27'd99_999_999);
`endif
endmodule

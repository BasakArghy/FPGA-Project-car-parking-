module output_handler(
    input        clk, reset,
    input  [1:0] disp_slot,
    input  [3:0] disp_key,
    input  [7:0] disp_toll,
    input  [7:0] disp_cumtoll,
    input  [7:0] disp_timer,
    input  [3:0] disp_mode,
    input        disp_full,
    input  [3:0] all_occupied,
    input  [3:0] ir_slot_sync,
    input        gate_active,
    output [6:0] seg,
    output [3:0] an,
    output [3:0] slot_leds,
    output       gate_led_out,
    output       full_led_out
);
    reg [16:0] refresh_cnt;
    always @(posedge clk or posedge reset)
        if (reset) refresh_cnt <= 17'd0;
        else       refresh_cnt <= refresh_cnt + 17'd1;

    wire [1:0] digit_sel = refresh_cnt[16:15];

    wire [3:0] digit_out;
    wire [3:0] an_wire;
    mux_display MUX(
        .disp_slot(disp_slot),   .disp_key(disp_key),
        .disp_toll(disp_toll),   .disp_cumtoll(disp_cumtoll),
        .disp_timer(disp_timer), .disp_mode(disp_mode),
        .digit_sel(digit_sel),   .digit_out(digit_out),
        .an_out(an_wire)
    );

    SevenSegDisplay SEG(.digit(digit_out), .seg(seg));
    assign an = an_wire;

    led_driver LD(
        .all_occupied(all_occupied), .ir_slot_sync(ir_slot_sync),
        .gate_active(gate_active),   .disp_full(disp_full),
        .slot_leds(slot_leds), .gate_led_out(gate_led_out), .full_led_out(full_led_out)
    );
endmodule

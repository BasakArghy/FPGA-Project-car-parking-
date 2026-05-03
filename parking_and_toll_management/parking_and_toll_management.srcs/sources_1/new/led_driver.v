module led_driver(
    input  [3:0] all_occupied,
    input  [3:0] ir_slot_sync,
    input        gate_active,
    input        disp_full,
    output [3:0] slot_leds,
    output       gate_led_out,
    output       full_led_out
);
    assign slot_leds    = all_occupied | ir_slot_sync;
    assign gate_led_out = gate_active;
    assign full_led_out = disp_full;
endmodule
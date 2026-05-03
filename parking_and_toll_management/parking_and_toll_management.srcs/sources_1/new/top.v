// ============================================================
//  TOP MODULE
//
//  Basys3 Switch Mapping (full switch-only input):
//   SW0  (V17) : ir_entry      - flip ON briefly: car at entry
//   SW1  (V16) : ir_exit       - reserved
//   SW2  (W16) : ir_slot[0]    - ON = car in slot 0
//   SW3  (W17) : ir_slot[1]    - ON = car in slot 1
//   SW4  (W15) : ir_slot[2]    - ON = car in slot 2
//   SW5  (V15) : ir_slot[3]    - ON = car in slot 3
//   SW6  (W14) : btn[0] key 1
//   SW7  (W13) : btn[1] key 2
//   SW8  (V2 ) : btn[2] key 3
//   SW9  (T3 ) : btn[3] key 4
//   SW10 (T2 ) : btn[4] key 5
//   SW11 (R3 ) : btn[5] key 6
//   SW12 (W2 ) : btn[6] key 7
//   SW13 (U1 ) : btn[7] key 8
//   SW14 (T1 ) : btn[8] confirm - flip ON to confirm key
//   reset: BTNC (U18)
// ============================================================
module top(
    input        clk,
    input        reset,
    input        ir_entry,
    input        ir_exit,
    input  [3:0] ir_slot,
    input  [8:0] btn,         // [7:0]=keys 1..8, [8]=confirm switch
    output [6:0] seg,
    output [3:0] an,
    output [3:0] slot_leds,
    output       gate_led,
    output       full_led
);
    wire tick_1hz;
    clock_divider CD(.clk(clk), .reset(reset), .tick_1hz(tick_1hz));

    wire entry_pulse, exit_req_pulse;
    wire [3:0] ir_slot_sync, slot_fall_pulse;
    input_handler IH(
        .clk(clk), .reset(reset),
        .ir_entry_raw(ir_entry),
        .ir_exit_raw(ir_exit),
        .ir_slot_raw(ir_slot),
        .entry_pulse(entry_pulse),
        .exit_req_pulse(exit_req_pulse),
        .ir_slot_sync(ir_slot_sync),
        .slot_fall_pulse(slot_fall_pulse)
    );

    wire [3:0] key_val;
    wire       key_confirm;
    key_input KI(
        .clk(clk), .reset(reset),
        .btn_raw(btn),
        .key_val(key_val),
        .key_confirm(key_confirm)
    );

    wire [1:0] mem_addr, cum_addr;
    wire       mem_wr_en, cum_wr_en;
    wire [7:0] mem_data, mem_out, cum_data_wr, cum_data_out;
    wire [2:0] toll_bracket;
    wire [7:0] toll_lookup;
    memory MEM(
        .clk(clk),
        .slot_addr(mem_addr), .slot_wr_en(mem_wr_en),
        .slot_data_in(mem_data), .slot_data_out(mem_out),
        .cum_addr(cum_addr), .cum_wr_en(cum_wr_en),
        .cum_data_in(cum_data_wr), .cum_data_out(cum_data_out),
        .toll_bracket(toll_bracket), .toll_lookup(toll_lookup)
    );

    wire [1:0] disp_slot;
    wire [3:0] disp_key;
    wire [7:0] disp_toll, disp_cumtoll, disp_timer;
    wire       disp_full;
    wire [3:0] disp_mode;
    wire [3:0] all_occupied;
    wire       gate_active;
    processor PROC(
        .clk(clk), .reset(reset), .tick_1hz(tick_1hz),
        .entry_pulse(entry_pulse),
        .slot_fall_pulse(slot_fall_pulse),
        .ir_slot_sync(ir_slot_sync),
        .key_val(key_val), .key_confirm(key_confirm),
        .mem_addr(mem_addr), .mem_wr_en(mem_wr_en), .mem_data(mem_data),
        .cum_addr(cum_addr), .cum_wr_en(cum_wr_en), .cum_data_wr(cum_data_wr),
        .toll_bracket(toll_bracket), .toll_lookup(toll_lookup),
        .cum_data_out(cum_data_out),
        .disp_slot(disp_slot), .disp_key(disp_key), .disp_toll(disp_toll),
        .disp_cumtoll(disp_cumtoll),
        .disp_timer(disp_timer), .disp_full(disp_full),
        .disp_mode(disp_mode),
        .all_occupied(all_occupied),
        .gate_led(gate_active)
    );

    output_handler OH(
        .clk(clk), .reset(reset),
        .disp_slot(disp_slot), .disp_key(disp_key), .disp_toll(disp_toll),
        .disp_cumtoll(disp_cumtoll),
        .disp_timer(disp_timer), .disp_full(disp_full),
        .disp_mode(disp_mode),
        .all_occupied(all_occupied),
        .ir_slot_sync(ir_slot_sync),
        .gate_active(gate_active),
        .seg(seg), .an(an),
        .slot_leds(slot_leds), .gate_led_out(gate_led),
        .full_led_out(full_led)
    );
endmodule

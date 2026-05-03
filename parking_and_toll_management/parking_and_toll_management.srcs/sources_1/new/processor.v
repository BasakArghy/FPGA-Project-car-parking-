// ============================================================
//  PROCESSOR (unchanged wiring)
// ============================================================
module processor(
    input        clk, reset, tick_1hz,
    input        entry_pulse,
    input  [3:0] slot_fall_pulse,
    input  [3:0] ir_slot_sync,
    input  [3:0] key_val,
    input        key_confirm,
    output [1:0] mem_addr,
    output       mem_wr_en,
    output [7:0] mem_data,
    output [1:0] cum_addr,
    output       cum_wr_en,
    output [7:0] cum_data_wr,
    output [2:0] toll_bracket,
    input  [7:0] toll_lookup,
    input  [7:0] cum_data_out,
    output [1:0] disp_slot,
    output [3:0] disp_key,
    output [7:0] disp_toll,
    output [7:0] disp_cumtoll,
    output [7:0] disp_timer,
    output       disp_full,
    output [3:0] disp_mode,
    output [3:0] all_occupied,
    output       gate_led
);
    wire [1:0] wr_slot, enqueue_slot, queue_front;
    wire       wr_en, wr_occupied, enqueue_en, dequeue_en;
    wire [7:0] wr_timer, wr_toll;
    wire       queue_empty, queue_full_flag;
    wire [7:0] timer0, timer1, timer2, timer3;
    wire [7:0] toll0,  toll1,  toll2,  toll3;

    register_file RF(
        .clk(clk), .reset(reset),
        .wr_slot(wr_slot), .wr_en(wr_en), .wr_occupied(wr_occupied),
        .wr_timer(wr_timer), .wr_toll(wr_toll),
        .enqueue_en(enqueue_en), .enqueue_slot(enqueue_slot),
        .dequeue_en(dequeue_en),
        .all_occupied(all_occupied),
        .timer0(timer0), .timer1(timer1), .timer2(timer2), .timer3(timer3),
        .toll0(toll0),   .toll1(toll1),   .toll2(toll2),   .toll3(toll3),
        .queue_front(queue_front),
        .queue_empty(queue_empty),
        .queue_full_flag(queue_full_flag)
    );

    wire mul_done, mul_start, add_cout;
    wire [7:0] alu_dur, alu_rate;
    wire [7:0] product_out, add_sum;

    alu ALU(
        .clk(clk), .reset(reset),
        .duration_secs(alu_dur), .rate_per_sec(alu_rate),
        .mul_start(mul_start), .product_out(product_out), .mul_done(mul_done),
        .add_a(8'd0), .add_b(8'd0), .add_sum(add_sum), .add_cout(add_cout)
    );

    fsm_control #(
        .GATE_OPEN_TIME(3),
        .SHOW_TOLL_TIME(5),
        .KEY_DISPLAY_TIME(4),
        .KEY_ERR_TIME(2)
    ) FSM(
        .clk(clk), .reset(reset), .tick_1hz(tick_1hz),
        .entry_pulse(entry_pulse),
        .slot_fall_pulse(slot_fall_pulse),
        .ir_slot_sync(ir_slot_sync),
        .all_occupied(all_occupied),
        .queue_front(queue_front), .queue_empty(queue_empty),
        .queue_full_flag(queue_full_flag),
        .toll_lookup(toll_lookup),
        .cum_data_out(cum_data_out),
        .mul_done(mul_done),
        .product_out(product_out),
        .key_val(key_val), .key_confirm(key_confirm),
        .wr_slot(wr_slot), .wr_en(wr_en), .wr_occupied(wr_occupied),
        .wr_timer(wr_timer), .wr_toll(wr_toll),
        .enqueue_en(enqueue_en), .enqueue_slot(enqueue_slot),
        .dequeue_en(dequeue_en),
        .mem_addr(mem_addr), .mem_wr_en(mem_wr_en), .mem_data(mem_data),
        .cum_addr(cum_addr), .cum_wr_en(cum_wr_en), .cum_data_wr(cum_data_wr),
        .toll_bracket(toll_bracket),
        .mul_start(mul_start), .alu_dur(alu_dur), .alu_rate(alu_rate),
        .disp_slot(disp_slot), .disp_key(disp_key), .disp_toll(disp_toll),
        .disp_cumtoll(disp_cumtoll),
        .disp_timer(disp_timer), .disp_full(disp_full),
        .disp_mode(disp_mode),
        .gate_led(gate_led)
    );
endmodule

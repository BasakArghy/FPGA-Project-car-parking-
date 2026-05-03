
module input_handler(
    input        clk, reset,
    input        ir_entry_raw,
    input        ir_exit_raw,
    input  [3:0] ir_slot_raw,
    output       entry_pulse,
    output       exit_req_pulse,
    output [3:0] ir_slot_sync,
    output [3:0] slot_fall_pulse
);
    ir_edge_detect entry_det(
        .clk(clk), .reset(reset),
        .ir_raw(ir_entry_raw), .ir_pulse(entry_pulse)
    );
    ir_edge_detect exit_det(
        .clk(clk), .reset(reset),
        .ir_raw(ir_exit_raw), .ir_pulse(exit_req_pulse)
    );
    slot_synchronizer slot_sync(
        .clk(clk), .reset(reset),
        .ir_slot_raw(ir_slot_raw), .ir_slot_sync(ir_slot_sync)
    );
    ir_fall_detect fd0(.clk(clk),.reset(reset),.ir_raw(ir_slot_sync[0]),.ir_fall_pulse(slot_fall_pulse[0]));
    ir_fall_detect fd1(.clk(clk),.reset(reset),.ir_raw(ir_slot_sync[1]),.ir_fall_pulse(slot_fall_pulse[1]));
    ir_fall_detect fd2(.clk(clk),.reset(reset),.ir_raw(ir_slot_sync[2]),.ir_fall_pulse(slot_fall_pulse[2]));
    ir_fall_detect fd3(.clk(clk),.reset(reset),.ir_raw(ir_slot_sync[3]),.ir_fall_pulse(slot_fall_pulse[3]));
endmodule

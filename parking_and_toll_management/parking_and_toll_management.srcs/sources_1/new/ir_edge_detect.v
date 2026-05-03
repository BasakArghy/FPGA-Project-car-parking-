module ir_edge_detect(
    input  clk, reset,
    input  ir_raw,
    output ir_pulse
);
    reg ir_prev;
    always @(posedge clk or posedge reset)
        if (reset) ir_prev <= 1'b0;
        else       ir_prev <= ir_raw;
    assign ir_pulse = ir_raw & ~ir_prev;
endmodule

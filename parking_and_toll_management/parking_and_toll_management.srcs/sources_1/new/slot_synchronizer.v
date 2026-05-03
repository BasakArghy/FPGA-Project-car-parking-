module slot_synchronizer #(
`ifdef SIMULATION
    parameter DEBOUNCE_MAX = 20'd3
`else
    parameter DEBOUNCE_MAX = 20'd1_000_000
`endif
)(
    input        clk, reset,
    input  [3:0] ir_slot_raw,
    output [3:0] ir_slot_sync
);
    reg [3:0] stage1, stage2, stable;
    reg [19:0] debounce_cnt [0:3];
    integer i;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            stage1 <= 4'b0;
            stage2 <= 4'b0;
            stable <= 4'b0;
            for (i = 0; i < 4; i = i + 1)
                debounce_cnt[i] <= 20'd0;
        end else begin
            stage1 <= ir_slot_raw;
            stage2 <= stage1;

            for (i = 0; i < 4; i = i + 1) begin
                if (stage2[i] == stable[i]) begin
                    debounce_cnt[i] <= 20'd0;
                end else if (debounce_cnt[i] >= DEBOUNCE_MAX) begin
                    stable[i] <= stage2[i];
                    debounce_cnt[i] <= 20'd0;
                end else begin
                    debounce_cnt[i] <= debounce_cnt[i] + 20'd1;
                end
            end
        end
    end

    assign ir_slot_sync = stable;
endmodule

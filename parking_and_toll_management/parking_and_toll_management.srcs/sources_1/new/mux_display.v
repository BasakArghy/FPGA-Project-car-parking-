module mux_display(
    input  [1:0] disp_slot,
    input  [3:0] disp_key,
    input  [7:0] disp_toll,
    input  [7:0] disp_cumtoll,
    input  [7:0] disp_timer,
    input  [3:0] disp_mode,
    input  [1:0] digit_sel,
    output reg [3:0] digit_out,
    output reg [3:0] an_out
);
    function [3:0] ds_to_an;
        input [1:0] ds;
        begin
            case (ds)
                2'd0: ds_to_an = 4'b0111;
                2'd1: ds_to_an = 4'b1011;
                2'd2: ds_to_an = 4'b1101;
                2'd3: ds_to_an = 4'b1110;
                default: ds_to_an = 4'b1111;
            endcase
        end
    endfunction

    localparam DM_NORMAL    = 4'd0;
    localparam DM_KEY_INFO  = 4'd1;
    localparam DM_KEY_WAIT  = 4'd2;
    localparam DM_KEY_ERR   = 4'd3;
    localparam DM_TOLL_CUR  = 4'd4;
    localparam DM_TOLL_CUM  = 4'd5;
    localparam DM_FULL      = 4'd6;

    always @(*) begin
        an_out    = ds_to_an(digit_sel);
        digit_out = 4'h0;

        case (disp_mode)

            DM_FULL: case (digit_sel)
                2'd0: digit_out = 4'hF;
                2'd1: digit_out = 4'hE;
                2'd2: digit_out = 4'hC;
                2'd3: digit_out = 4'hC;
            endcase

            DM_KEY_INFO: case (digit_sel)
                2'd0: digit_out = {2'b00, disp_slot};
                2'd1: digit_out = 4'hD;
                2'd2: digit_out = 4'hD;
                2'd3: digit_out = disp_key;
            endcase

            DM_KEY_WAIT: case (digit_sel)
                2'd0: digit_out = {2'b00, disp_slot};
                2'd1: digit_out = 4'hD;
                2'd2: digit_out = 4'hD;
                2'd3: digit_out = 4'hD;
            endcase

            DM_KEY_ERR: case (digit_sel)
                2'd0: digit_out = 4'hE;
                2'd1: digit_out = 4'hA;
                2'd2: digit_out = 4'hA;
                2'd3: digit_out = 4'hD;
            endcase

            DM_TOLL_CUR: case (digit_sel)
                2'd0: digit_out = {2'b00, disp_slot};
                2'd1: digit_out = 4'hD;
                2'd2: digit_out = disp_toll[7:4];
                2'd3: digit_out = disp_toll[3:0];
            endcase

            DM_TOLL_CUM: case (digit_sel)
                2'd0: digit_out = {2'b00, disp_slot};
                2'd1: digit_out = 4'hE;
                2'd2: digit_out = disp_cumtoll[7:4];
                2'd3: digit_out = disp_cumtoll[3:0];
            endcase

            default: case (digit_sel)
                2'd0: digit_out = {2'b00, disp_slot};
                2'd1: digit_out = 4'hD;
                2'd2: digit_out = disp_timer[7:4];
                2'd3: digit_out = disp_timer[3:0];
            endcase

        endcase
    end
endmodule

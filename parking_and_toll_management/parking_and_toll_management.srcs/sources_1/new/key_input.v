// ============================================================
//  KEY INPUT
//  btn_raw[7:0] : one-hot key switches for keys 1..8
//  btn_raw[8]   : confirm switch
//  Rising edge of btn_raw[8] fires key_confirm for one cycle.
// ============================================================
module key_input(
    input        clk, reset,
    input  [8:0] btn_raw,
    output [3:0] key_val,
    output       key_confirm
);
    reg [8:0] s1, s2;
    always @(posedge clk or posedge reset)
        if (reset) begin s1 <= 9'b0; s2 <= 9'b0; end
        else       begin s1 <= btn_raw; s2 <= s1; end

    function [3:0] decode_key;
        input [7:0] keys;
        begin
            casez (keys)
                8'b???????1: decode_key = 4'h1;
                8'b??????10: decode_key = 4'h2;
                8'b?????100: decode_key = 4'h3;
                8'b????1000: decode_key = 4'h4;
                8'b???10000: decode_key = 4'h5;
                8'b??100000: decode_key = 4'h6;
                8'b?1000000: decode_key = 4'h7;
                8'b10000000: decode_key = 4'h8;
                default:     decode_key = 4'h0;
            endcase
        end
    endfunction

    assign key_val = decode_key(s2[7:0]);

    reg confirm_prev;
    always @(posedge clk or posedge reset)
        if (reset) confirm_prev <= 1'b0;
        else       confirm_prev <= s2[8];
    assign key_confirm = s2[8] & ~confirm_prev;
endmodule

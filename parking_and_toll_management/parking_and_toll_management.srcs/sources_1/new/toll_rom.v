module toll_rom(
    input  [2:0] bracket,
    output reg [7:0] toll
);
    // Per-second toll rate selected by parking duration bracket.
    always @(*) case (bracket)
        3'd0: toll = 8'd1;
        3'd1: toll = 8'd2;
        3'd2: toll = 8'd3;
        3'd3: toll = 8'd4;
        3'd4: toll = 8'd5;
        default: toll = 8'd0;
    endcase
endmodule

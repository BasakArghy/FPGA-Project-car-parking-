// ------------------------------------------------------------
// SevenSegDisplay - 4-bit hex ? active-low 7-segment
// ------------------------------------------------------------
module SevenSegDisplay(
    input      [3:0] digit,
    output reg [6:0] seg
);
    always @(*) case (digit)
        4'h0: seg = 7'b0000001;
        4'h1: seg = 7'b1001111;
        4'h2: seg = 7'b0010010;
        4'h3: seg = 7'b0000110;
        4'h4: seg = 7'b1001100;
        4'h5: seg = 7'b0100100;
        4'h6: seg = 7'b0100000;
        4'h7: seg = 7'b0001111;
        4'h8: seg = 7'b0000000;
        4'h9: seg = 7'b0000100;
        4'hA: seg = 7'b0001000;   // A / used as 'r' approximate
        4'hB: seg = 7'b1100000;   // b / used as 'K' approximate
        4'hC: seg = 7'b0110001;   // C / L approximate
        4'hD: seg = 7'b1111110;   // dash  -
        4'hE: seg = 7'b0110000;   // E / = (equals)
        4'hF: seg = 7'b0111000;   // F
        default: seg = 7'b1111111;
    endcase
endmodule

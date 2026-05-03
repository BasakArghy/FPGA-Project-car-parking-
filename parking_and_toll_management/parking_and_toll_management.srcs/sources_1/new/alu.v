module alu(
    input        clk, reset,
    input  [7:0] duration_secs,
    input  [7:0] rate_per_sec,
    input        mul_start,
    output [7:0] product_out,
    output       mul_done,
    input  [7:0] add_a, add_b,
    output [7:0] add_sum,
    output       add_cout
);
    wire [15:0] toll_product;
    assign toll_product = duration_secs * rate_per_sec;
    assign product_out = (toll_product > 16'd255) ? 8'hFF : toll_product[7:0];
    assign mul_done    = mul_start;

    wire carry_mid;
    CLA_Adder lo(
        .A(add_a[3:0]), .B(add_b[3:0]), .Cin(1'b0),
        .Sum(add_sum[3:0]), .Cout(carry_mid)
    );
    CLA_Adder hi(
        .A(add_a[7:4]), .B(add_b[7:4]), .Cin(carry_mid),
        .Sum(add_sum[7:4]), .Cout(add_cout)
    );
endmodule

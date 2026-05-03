module Multiplier(
    input        clk, reset, qm,
    input  [4:0] multiplicand, multiplier,
    output [8:0] product,
    output       done
);
    wire [3:0] T, A_out, B_out, Q_out;
    wire L, Pz, Q1, As;
    localparam [3:0] K = 4'd4;

    control_top ctrl(
        .clk(clk), .reset(reset), .Pz(Pz), .qm(qm), .Q1(Q1), .T(T), .L(L)
    );
    mul dp(
        .clk(clk), .reset(reset), .T1(T[1]), .T2(T[2]), .T3(T[3]), .L(L),
        .B_in(multiplicand[3:0]), .Q_in(multiplier[3:0]),
        .Bs(multiplicand[4]),     .Qs(multiplier[4]),
        .A_out(A_out), .Q_out(Q_out), .B_out(B_out),
        .k(K), .Q1(Q1), .Pz(Pz), .As(As)
    );
    assign product = {As, A_out, Q_out};
    assign done    = T[0];
endmodule

module mul(
    input        clk, reset, T1, T2, T3, L,
    input  [3:0] B_in, Q_in,
    input        Bs, Qs,
    output [3:0] A_out, Q_out, B_out,
    input  [3:0] k,
    output       Q1, Pz,
    output reg   As
);
    wire [3:0] sum;
    wire       Cout;
    reg  [3:0] P;
    reg        E;

    assign Q1 = Q_out[0];
    assign Pz = (P == 4'b0000);

    CLA_Adder Adder(.A(A_out), .B(B_out), .Cin(1'b0), .Sum(sum), .Cout(Cout));

    wire [1:0] A_sel = (T1 | L) ? 2'b10 : T3 ? 2'b01 : 2'b00;
    Shifter A_reg(.clk(clk), .reset(reset), .sel(A_sel), .serial_in(E),
                  .data_in(T1 ? 4'b0000 : sum), .data_out(A_out));

    Shifter B_reg(.clk(clk), .reset(reset), .sel(T1 ? 2'b10 : 2'b00),
                  .serial_in(1'b0), .data_in(B_in), .data_out(B_out));

    wire [1:0] Q_sel = T1 ? 2'b10 : T3 ? 2'b01 : 2'b00;
    Shifter Q_reg(.clk(clk), .reset(reset), .sel(Q_sel),
                  .serial_in(A_out[0]), .data_in(Q_in), .data_out(Q_out));

    always @(posedge clk or posedge reset)
        if (reset) E <= 0;
        else if (T1) E <= 0;
        else if (L)  E <= Cout;
        else if (T3) E <= 0;

    always @(posedge clk or posedge reset)
        if (reset) P <= 0;
        else if (T1) P <= k;
        else if (T2) P <= P - 1'b1;

    always @(posedge clk or posedge reset)
        if (reset) As <= 0;
        else if (T1) As <= Bs ^ Qs;
endmodule
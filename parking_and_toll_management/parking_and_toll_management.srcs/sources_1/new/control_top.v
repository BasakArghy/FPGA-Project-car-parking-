// ============================================================
//  MULTIPLIER BLOCK (unchanged)
// ============================================================

module control_top(
    input        clk, reset, Pz, qm, Q1,
    output [3:0] T,
    output       L
);
    wire G1_Q, G2_Q;
    wire JG1 = (T[0] & qm) | T[2];
    wire KG1 = 1'b1;
    JK G1(.J(JG1), .K(KG1), .clk(clk), .reset(reset), .Q(G1_Q));
    wire JG2 = T[1];
    wire KG2 = T[3] & Pz;
    JK G2(.J(JG2), .K(KG2), .clk(clk), .reset(reset), .Q(G2_Q));
    decoder dec(.in({G2_Q, G1_Q}), .out(T));
    assign L = Q1 & T[2];
endmodule
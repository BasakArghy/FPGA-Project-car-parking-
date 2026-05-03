module cumulative_toll_ram(
    input        clk,
    input  [1:0] addr,
    input        wr_en,
    input  [7:0] data_in,
    output [7:0] data_out
);
    reg [7:0] ram [0:3];
    integer i;
    initial for (i = 0; i < 4; i = i + 1) ram[i] = 8'h00;
    always @(posedge clk)
        if (wr_en) ram[addr] <= data_in;
    assign data_out = ram[addr];
endmodule
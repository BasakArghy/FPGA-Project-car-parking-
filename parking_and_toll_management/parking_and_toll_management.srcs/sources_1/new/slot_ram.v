// ============================================================
//  MEMORY
//    slot_ram           : 4×8 occupancy flags RAM
//    cumulative_toll_ram: 4×8 per-slot running toll total
//    toll_rom           : bracket ? taka (combinational)
// ============================================================

module slot_ram(
    input        clk,
    input  [1:0] addr,
    input        wr_en,
    input  [7:0] data_in,
    output reg [7:0] data_out
);
    reg [7:0] ram [0:3];
    integer i;
    initial for (i = 0; i < 4; i = i + 1) ram[i] = 8'h00;
    always @(posedge clk) begin
        if (wr_en) ram[addr] <= data_in;
        data_out <= ram[addr];
    end
endmodule
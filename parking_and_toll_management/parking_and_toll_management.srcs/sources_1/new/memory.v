module memory(
    input        clk,
    input  [1:0] slot_addr,
    input        slot_wr_en,
    input  [7:0] slot_data_in,
    output [7:0] slot_data_out,
    input  [1:0] cum_addr,
    input        cum_wr_en,
    input  [7:0] cum_data_in,
    output [7:0] cum_data_out,
    input  [2:0] toll_bracket,
    output [7:0] toll_lookup
);
    slot_ram sr(
        .clk(clk), .addr(slot_addr),
        .wr_en(slot_wr_en), .data_in(slot_data_in), .data_out(slot_data_out)
    );
    cumulative_toll_ram cr(
        .clk(clk), .addr(cum_addr),
        .wr_en(cum_wr_en), .data_in(cum_data_in), .data_out(cum_data_out)
    );
    toll_rom tr(.bracket(toll_bracket), .toll(toll_lookup));
endmodule
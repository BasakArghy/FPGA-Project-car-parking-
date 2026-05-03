// ============================================================
//  FSM CONTROL - 13-state main controller
//
//  ?? KEY FIXES ???????????????????????????????????????????????
//
//  FIX 1 - key_cnt initialised in S_CHECK_SLOT (not inside
//           S_SHOW_KEY).  Inside S_SHOW_KEY the register is
//           ONLY decremented (never unconditionally reset).
//           This allows the 1-Hz countdown to work correctly.
//
//  FIX 2 - gate_cnt for exit gate is initialised in
//           S_SHOW_TOLL_CUM just before the S_OPEN_EXIT
//           transition.  S_OPEN_EXIT stays in-state and
//           decrements gate_cnt each tick_1hz, then moves to
//           S_IDLE.  The duplicate override block (which used
//           to appear after the main case statement) is gone.
//
//  FIX 3 - show_cnt is re-initialised in S_SHOW_TOLL_CUR
//           when transitioning to S_SHOW_TOLL_CUM (was already
//           present in v2 - confirmed correct, kept as-is).
// ============================================================
module fsm_control #(
    parameter GATE_OPEN_TIME   = 3,
    parameter SHOW_TOLL_TIME   = 5,
    parameter KEY_DISPLAY_TIME = 4,
    parameter KEY_ERR_TIME     = 2,
    parameter FULL_DISPLAY_TIME = 3
)(
    input        clk, reset, tick_1hz,
    input        entry_pulse,
    input  [3:0] slot_fall_pulse,
    input  [3:0] ir_slot_sync,
    input  [3:0] all_occupied,
    input  [1:0] queue_front,
    input        queue_empty,
    input        queue_full_flag,
    input  [7:0] toll_lookup,
    input  [7:0] cum_data_out,
    input        mul_done,
    input  [7:0] product_out,
    input  [3:0] key_val,
    input        key_confirm,

    output reg [1:0] wr_slot,
    output reg       wr_en,
    output reg       wr_occupied,
    output reg [7:0] wr_timer,
    output reg [7:0] wr_toll,
    output reg       enqueue_en,
    output reg [1:0] enqueue_slot,
    output reg       dequeue_en,

    output reg [1:0] mem_addr,
    output reg       mem_wr_en,
    output reg [7:0] mem_data,

    output reg [1:0] cum_addr,
    output reg       cum_wr_en,
    output reg [7:0] cum_data_wr,

    output reg [2:0] toll_bracket,

    output reg       mul_start,
    output reg [7:0] alu_dur,
    output reg [7:0] alu_rate,

    output reg [1:0] disp_slot,
    output reg [3:0] disp_key,
    output reg [7:0] disp_toll,
    output reg [7:0] disp_cumtoll,
    output reg [7:0] disp_timer,
    output reg       disp_full,
    output reg [3:0] disp_mode,
    output reg       gate_led
);
    // ---- Display mode encoding ----
    localparam DM_NORMAL    = 4'd0;
    localparam DM_KEY_INFO  = 4'd1;
    localparam DM_KEY_WAIT  = 4'd2;
    localparam DM_KEY_ERR   = 4'd3;
    localparam DM_TOLL_CUR  = 4'd4;
    localparam DM_TOLL_CUM  = 4'd5;
    localparam DM_FULL      = 4'd6;

    // ---- State encoding ----
    localparam S_IDLE          = 4'd0;
    localparam S_CHECK_SLOT    = 4'd1;
    localparam S_SHOW_KEY      = 4'd2;
    localparam S_WAIT_KEY      = 4'd3;
    localparam S_KEY_ERR       = 4'd4;
    localparam S_OPEN_ENTRY    = 4'd5;
    localparam S_PARK          = 4'd6;
    localparam S_PROCESS_EXIT  = 4'd7;
    localparam S_CALC_TOLL     = 4'd8;
    localparam S_SHOW_TOLL_CUR = 4'd9;
    localparam S_SHOW_TOLL_CUM = 4'd10;
    localparam S_OPEN_EXIT     = 4'd11;
    localparam S_FULL          = 4'd12;

    reg [3:0] state;
    reg [2:0] gate_cnt;
    reg [2:0] show_cnt;
    reg [2:0] key_cnt;        // KEY_DISPLAY_TIME countdown
    reg [2:0] err_cnt;        // KEY_ERR_TIME countdown
    reg [2:0] full_cnt;       // FULL_DISPLAY_TIME countdown
    reg [1:0] assigned_slot;
    reg [3:0] assigned_key;
    reg [7:0] park_timer [0:3];
    reg [7:0] exit_toll_latch;
    reg [1:0] exit_slot_latch;
    reg [3:0] exit_armed;
    reg [3:0] key_lfsr;
    wire [8:0] cum_toll_sum;
    assign cum_toll_sum = {1'b0, cum_data_out} + {1'b0, product_out};

    // ---- Bracket function ----
    function [2:0] get_bracket;
        input [7:0] secs;
        begin
            if      (secs <= 8'd5)  get_bracket = 3'd0;
            else if (secs <= 8'd10) get_bracket = 3'd1;
            else if (secs <= 8'd20) get_bracket = 3'd2;
            else if (secs <= 8'd60) get_bracket = 3'd3;
            else                    get_bracket = 3'd4;
        end
    endfunction

    function [3:0] random_key_1_to_8;
        input [3:0] seed;
        begin
            random_key_1_to_8 = {1'b0, seed[2:0]} + 4'd1;
        end
    endfunction

    // ---- Per-slot 1 Hz timer ----
    integer t;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (t = 0; t < 4; t = t + 1) park_timer[t] <= 8'h00;
        end else begin
            if (tick_1hz) begin
                if (ir_slot_sync[0] && park_timer[0] < 8'hFF) park_timer[0] <= park_timer[0] + 8'd1;
                if (ir_slot_sync[1] && park_timer[1] < 8'hFF) park_timer[1] <= park_timer[1] + 8'd1;
                if (ir_slot_sync[2] && park_timer[2] < 8'hFF) park_timer[2] <= park_timer[2] + 8'd1;
                if (ir_slot_sync[3] && park_timer[3] < 8'hFF) park_timer[3] <= park_timer[3] + 8'd1;
            end
            if (wr_en && !wr_occupied)
                park_timer[wr_slot] <= 8'h00;
        end
    end

    // ====================================================
    // Main FSM
    // ====================================================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state             <= S_IDLE;
            gate_led          <= 1'b0;
            disp_full         <= 1'b0;
            disp_mode         <= DM_NORMAL;
            disp_toll         <= 8'h00;
            disp_cumtoll      <= 8'h00;
            disp_timer        <= 8'h00;
            disp_slot         <= 2'd0;
            disp_key          <= 4'd0;
            wr_en             <= 1'b0;
            wr_occupied       <= 1'b0;
            wr_timer          <= 8'h00;
            wr_toll           <= 8'h00;
            wr_slot           <= 2'd0;
            enqueue_en        <= 1'b0;
            enqueue_slot      <= 2'd0;
            dequeue_en        <= 1'b0;
            mem_wr_en         <= 1'b0;
            mem_addr          <= 2'd0;
            mem_data          <= 8'h00;
            cum_wr_en         <= 1'b0;
            cum_addr          <= 2'd0;
            cum_data_wr       <= 8'h00;
            toll_bracket      <= 3'd0;
            mul_start         <= 1'b0;
            alu_dur           <= 8'd0;
            alu_rate          <= 8'd1;
            gate_cnt          <= 3'd0;
            show_cnt          <= 3'd0;
            key_cnt           <= 3'd0;
            err_cnt           <= 3'd0;
            full_cnt          <= 3'd0;
            assigned_slot     <= 2'd0;
            assigned_key      <= 4'd0;
            exit_toll_latch   <= 8'h00;
            exit_slot_latch   <= 2'd0;
            exit_armed        <= 4'b0000;
            key_lfsr          <= 4'b1011;
        end else begin
            // ?? Pulse defaults (one clock wide) ??????????????
            wr_en      <= 1'b0;
            enqueue_en <= 1'b0;
            dequeue_en <= 1'b0;
            mem_wr_en  <= 1'b0;
            cum_wr_en  <= 1'b0;
            mul_start  <= 1'b0;
            key_lfsr   <= {key_lfsr[2:0], key_lfsr[3] ^ key_lfsr[2]};

            case (state)

                // ============================================
                // S_IDLE
                // ============================================
                S_IDLE: begin
                    disp_mode  <= DM_NORMAL;
                    disp_full  <= 1'b0;
                    gate_led   <= 1'b0;
                    exit_armed <= all_occupied & ir_slot_sync;

                    if (!queue_empty) begin
                        disp_slot  <= queue_front;
                        disp_timer <= park_timer[queue_front];
                    end

                    if (entry_pulse) begin
                        if (queue_full_flag || (&all_occupied) || (&ir_slot_sync)) begin
                            full_cnt <= FULL_DISPLAY_TIME[2:0] - 3'd1;
                            state <= S_FULL;
                        end else
                            state <= S_CHECK_SLOT;
                    end
                    else if (slot_fall_pulse[0] && exit_armed[0] && all_occupied[0]) begin
                        exit_slot_latch <= 2'd0; state <= S_PROCESS_EXIT;
                    end else if (slot_fall_pulse[1] && exit_armed[1] && all_occupied[1]) begin
                        exit_slot_latch <= 2'd1; state <= S_PROCESS_EXIT;
                    end else if (slot_fall_pulse[2] && exit_armed[2] && all_occupied[2]) begin
                        exit_slot_latch <= 2'd2; state <= S_PROCESS_EXIT;
                    end else if (slot_fall_pulse[3] && exit_armed[3] && all_occupied[3]) begin
                        exit_slot_latch <= 2'd3; state <= S_PROCESS_EXIT;
                    end
                end

                // ============================================
                // S_CHECK_SLOT - find lowest free slot
                // FIX 1: key_cnt is initialised HERE so that
                //         S_SHOW_KEY's counter is correct from
                //         the very first tick.
                // ============================================
                S_CHECK_SLOT: begin
                    if (!all_occupied[0] && !ir_slot_sync[0]) begin
                        assigned_slot <= 2'd0;
                        assigned_key  <= random_key_1_to_8(key_lfsr);
                        key_cnt       <= KEY_DISPLAY_TIME[2:0] - 3'd1;
                        state         <= S_SHOW_KEY;
                    end else if (!all_occupied[1] && !ir_slot_sync[1]) begin
                        assigned_slot <= 2'd1;
                        assigned_key  <= random_key_1_to_8(key_lfsr);
                        key_cnt       <= KEY_DISPLAY_TIME[2:0] - 3'd1;
                        state         <= S_SHOW_KEY;
                    end else if (!all_occupied[2] && !ir_slot_sync[2]) begin
                        assigned_slot <= 2'd2;
                        assigned_key  <= random_key_1_to_8(key_lfsr);
                        key_cnt       <= KEY_DISPLAY_TIME[2:0] - 3'd1;
                        state         <= S_SHOW_KEY;
                    end else if (!all_occupied[3] && !ir_slot_sync[3]) begin
                        assigned_slot <= 2'd3;
                        assigned_key  <= random_key_1_to_8(key_lfsr);
                        key_cnt       <= KEY_DISPLAY_TIME[2:0] - 3'd1;
                        state         <= S_SHOW_KEY;
                    end else begin
                        full_cnt <= FULL_DISPLAY_TIME[2:0] - 3'd1;
                        state <= S_FULL;
                    end
                end

                // ============================================
                // S_SHOW_KEY - display key info for KEY_DISPLAY_TIME ticks
                //
                // FIX 1 (core): key_cnt is NOT reset here.
                // The unconditional "key_cnt <= KDT-1" that
                // appeared in v2 ran every 10 ns clock cycle
                // and perpetually overwrote the decrement that
                // only happened at 1 Hz, so the counter was
                // always reloaded before it could reach zero.
                // Removing it lets the 1 Hz decrement stick.
                // ============================================
                S_SHOW_KEY: begin
                    disp_mode <= DM_KEY_INFO;
                    disp_slot <= assigned_slot;
                    disp_key  <= assigned_key;
                    // key_cnt was loaded in S_CHECK_SLOT - only touch it here
                    if (tick_1hz) begin
                        if (key_cnt == 3'd0)
                            state <= S_WAIT_KEY;
                        else
                            key_cnt <= key_cnt - 3'd1;
                    end
                end

                // ============================================
                // S_WAIT_KEY - wait for 4-bit key + confirm
                //   Correct key  ? S_OPEN_ENTRY
                //   Wrong key    ? S_KEY_ERR (with err_cnt init)
                // ============================================
                S_WAIT_KEY: begin
                    disp_mode <= DM_KEY_WAIT;
                    disp_slot <= assigned_slot;
                    disp_key  <= assigned_key;
                    if (key_confirm) begin
                        if (key_val == assigned_key)
                            state <= S_OPEN_ENTRY;
                        else begin
                            err_cnt <= KEY_ERR_TIME[2:0] - 3'd1;
                            state   <= S_KEY_ERR;
                        end
                    end
                end

                // ============================================
                // S_KEY_ERR - show error screen for KEY_ERR_TIME ticks
                // err_cnt was loaded in S_WAIT_KEY ? no reset needed here.
                // ============================================
                S_KEY_ERR: begin
                    disp_mode <= DM_KEY_ERR;
                    if (tick_1hz) begin
                        if (err_cnt == 3'd0)
                            state <= S_WAIT_KEY;
                        else
                            err_cnt <= err_cnt - 3'd1;
                    end
                end

                // ============================================
                // S_OPEN_ENTRY - mark slot occupied, open gate
                // ============================================
                S_OPEN_ENTRY: begin
                    disp_mode    <= DM_NORMAL;
                    gate_led     <= 1'b1;
                    wr_slot      <= assigned_slot;
                    wr_en        <= 1'b1;
                    wr_occupied  <= 1'b1;
                    wr_timer     <= 8'h00;
                    wr_toll      <= 8'h00;
                    mem_addr     <= assigned_slot;
                    mem_wr_en    <= 1'b1;
                    mem_data     <= 8'd1;
                    enqueue_en   <= 1'b1;
                    enqueue_slot <= assigned_slot;
                    disp_slot    <= assigned_slot;
                    disp_timer   <= 8'h00;
                    gate_cnt     <= GATE_OPEN_TIME[2:0] - 3'd1;
                    state        <= S_PARK;
                end

                // ============================================
                // S_PARK - gate countdown; slot timer auto-runs
                // when ir_slot_sync goes HIGH (car in slot).
                // gate_cnt was loaded in S_OPEN_ENTRY.
                // ============================================
                S_PARK: begin
                    disp_mode  <= DM_NORMAL;
                    disp_slot  <= assigned_slot;
                    disp_timer <= park_timer[assigned_slot];
                    if (tick_1hz) begin
                        if (gate_cnt == 3'd0) begin
                            gate_led <= 1'b0;
                            state    <= S_IDLE;
                        end else
                            gate_cnt <= gate_cnt - 3'd1;
                    end
                end

                // ============================================
                // S_PROCESS_EXIT - capture slot timer, free slot
                // ============================================
                S_PROCESS_EXIT: begin
                    toll_bracket    <= get_bracket(park_timer[exit_slot_latch]);
                    alu_dur         <= park_timer[exit_slot_latch];
                    wr_slot         <= exit_slot_latch;
                    wr_en           <= 1'b1;
                    wr_occupied     <= 1'b0;
                    wr_timer        <= park_timer[exit_slot_latch];
                    wr_toll         <= 8'h00;
                    mem_addr        <= exit_slot_latch;
                    mem_wr_en       <= 1'b1;
                    mem_data        <= 8'd0;
                    cum_addr        <= exit_slot_latch;
                    state           <= S_CALC_TOLL;
                end

                // ============================================
                // S_CALC_TOLL - latch toll from ROM, update
                // cumulative, dequeue.
                // The ROM stores per-second rate. The ALU
                // multiplier calculates:
                //     toll = parked seconds * per-second rate
                // ============================================
                S_CALC_TOLL: begin
                    mul_start <= 1'b1;
                    cum_addr  <= exit_slot_latch;
                    alu_rate  <= toll_lookup;
                    if (mul_done) begin
                        mul_start       <= 1'b0;
                        exit_toll_latch <= product_out;
                        wr_slot         <= exit_slot_latch;
                        wr_en           <= 1'b1;
                        wr_occupied     <= 1'b0;
                        wr_timer        <= park_timer[exit_slot_latch];
                        wr_toll         <= product_out;
                        cum_addr        <= exit_slot_latch;
                        cum_wr_en       <= 1'b1;
                        cum_data_wr     <= cum_toll_sum[8] ? 8'hFF : cum_toll_sum[7:0];
                        dequeue_en      <= 1'b1;
                        disp_slot       <= exit_slot_latch;
                        disp_toll       <= product_out;
                        disp_cumtoll    <= cum_toll_sum[8] ? 8'hFF : cum_toll_sum[7:0];
                        show_cnt        <= SHOW_TOLL_TIME[2:0] - 3'd1;
                        state           <= S_SHOW_TOLL_CUR;
                    end
                end

                // ============================================
                // S_SHOW_TOLL_CUR - current toll screen
                // show_cnt was loaded in S_CALC_TOLL.
                // Re-loads show_cnt for the CUM screen.
                // ============================================
                S_SHOW_TOLL_CUR: begin
                    disp_mode <= DM_TOLL_CUR;
                    if (tick_1hz) begin
                        if (show_cnt == 3'd0) begin
                            show_cnt <= SHOW_TOLL_TIME[2:0] - 3'd1;
                            state    <= S_SHOW_TOLL_CUM;
                        end else
                            show_cnt <= show_cnt - 3'd1;
                    end
                end

                // ============================================
                // S_SHOW_TOLL_CUM - cumulative toll screen
                // show_cnt was re-loaded in S_SHOW_TOLL_CUR.
                //
                // FIX 2: gate_cnt for S_OPEN_EXIT is
                //         initialised HERE so that S_OPEN_EXIT
                //         sees the correct starting count
                //         immediately on entry (not one cycle
                //         late with an overwritten register).
                // ============================================
                S_SHOW_TOLL_CUM: begin
                    disp_mode <= DM_TOLL_CUM;
                    if (tick_1hz) begin
                        if (show_cnt == 3'd0) begin
                            gate_cnt <= GATE_OPEN_TIME[2:0] - 3'd1; // FIX 2
                            state    <= S_OPEN_EXIT;
                        end else
                            show_cnt <= show_cnt - 3'd1;
                    end
                end

                // ============================================
                // S_OPEN_EXIT - hold exit gate open for
                // GATE_OPEN_TIME ticks then return to S_IDLE.
                //
                // FIX 2 (core): In v2 this state immediately
                // assigned state<=S_IDLE while simultaneously
                // setting gate_cnt, so the gate closed after
                // just one clock.  A duplicate "override" block
                // outside the case statement tried to fix this
                // but read a stale state value.
                // Now: stay in S_OPEN_EXIT, decrement gate_cnt
                // on each tick_1hz, then transition.
                // The duplicate block is removed entirely.
                // ============================================
                S_OPEN_EXIT: begin
                    gate_led <= 1'b1;
                    // gate_cnt was loaded in S_SHOW_TOLL_CUM
                    if (tick_1hz) begin
                        if (gate_cnt == 3'd0) begin
                            gate_led <= 1'b0;
                            state    <= S_IDLE;
                        end else
                            gate_cnt <= gate_cnt - 3'd1;
                    end
                end

                // ============================================
                // S_FULL
                // ============================================
                S_FULL: begin
                    disp_mode <= DM_FULL;
                    disp_full <= 1'b1;
                    gate_led  <= 1'b0;
                    if (tick_1hz) begin
                        if (full_cnt == 3'd0)
                            state <= S_IDLE;
                        else
                            full_cnt <= full_cnt - 3'd1;
                    end
                end

                default: state <= S_IDLE;

            endcase

            // ?? NOTE ?????????????????????????????????????????
            // The v2 "gate-open exit countdown override" block
            // that appeared here has been REMOVED.  It caused
            // a race with the case statement's state<=S_IDLE
            // assignment and prevented correct gate timing.
            // Gate timing is now handled entirely within the
            // S_OPEN_EXIT case above.
            // ?????????????????????????????????????????????????
        end
    end
endmodule

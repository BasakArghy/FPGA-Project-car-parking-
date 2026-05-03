// ============================================================
//  REGISTER FILE (unchanged)
// ============================================================
module register_file(
    input        clk, reset,
    input  [1:0] wr_slot,
    input        wr_en,
    input        wr_occupied,
    input  [7:0] wr_timer,
    input  [7:0] wr_toll,
    input        enqueue_en,
    input  [1:0] enqueue_slot,
    input        dequeue_en,
    output [3:0] all_occupied,
    output [7:0] timer0, timer1, timer2, timer3,
    output [7:0] toll0,  toll1,  toll2,  toll3,
    output [1:0] queue_front,
    output       queue_empty,
    output       queue_full_flag
);
    reg        occupied [0:3];
    reg [7:0]  timers   [0:3];
    reg [7:0]  tolls    [0:3];

    reg [1:0]  queue  [0:3];
    reg [1:0]  head, tail;
    reg [2:0]  count;

    integer k;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (k = 0; k < 4; k = k + 1) begin
                occupied[k] <= 1'b0;
                timers[k]   <= 8'h00;
                tolls[k]    <= 8'h00;
            end
            head <= 2'd0; tail <= 2'd0; count <= 3'd0;
            queue[0] <= 2'd0; queue[1] <= 2'd0;
            queue[2] <= 2'd0; queue[3] <= 2'd0;
        end else begin
            if (wr_en) begin
                occupied[wr_slot] <= wr_occupied;
                timers[wr_slot]   <= wr_timer;
                tolls[wr_slot]    <= wr_toll;
            end
            if (enqueue_en && count < 3'd4) begin
                queue[tail] <= enqueue_slot;
                tail        <= tail + 2'd1;
                count       <= count + 3'd1;
            end
            if (dequeue_en && count > 3'd0) begin
                head  <= head + 2'd1;
                count <= count - 3'd1;
            end
        end
    end

    assign all_occupied    = {occupied[3], occupied[2], occupied[1], occupied[0]};
    assign timer0 = timers[0]; assign timer1 = timers[1];
    assign timer2 = timers[2]; assign timer3 = timers[3];
    assign toll0  = tolls[0];  assign toll1  = tolls[1];
    assign toll2  = tolls[2];  assign toll3  = tolls[3];
    assign queue_front     = queue[head];
    assign queue_empty     = (count == 3'd0);
    assign queue_full_flag = (count == 3'd4);
endmodule
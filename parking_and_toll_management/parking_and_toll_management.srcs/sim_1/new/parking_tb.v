// ============================================================
//  TESTBENCH v3
//
//  `define SIMULATION activates the 10-cycle tick in
//  clock_divider.  Timing for timed states at 1 tick/10 cycles:
//    KEY_DISPLAY_TIME=4  ? need ~40 clk cycles in S_SHOW_KEY
//    GATE_OPEN_TIME=3    ? need ~30 clk cycles in S_PARK /
//                          S_OPEN_EXIT
//    SHOW_TOLL_TIME=5    ? need ~50 clk cycles per toll screen
//    KEY_ERR_TIME=2      ? need ~20 clk cycles in S_KEY_ERR
//
//  Driver procedure per car:
//    1. Pulse ir_entry (SW0: ON then OFF)
//    2. Wait > 40 cycles for S_SHOW_KEY to finish
//    3. Set correct key switch (btn[3:0])
//    4. Pulse confirm (btn[4]: 0?1?0)
//    5. Wait a few cycles; set slot switch ON (ir_slot[n])
//    6. To exit: set slot switch OFF (ir_slot[n])
//    7. Wait for both toll screens + gate
// ============================================================
`define SIMULATION
`timescale 1ns / 1ps
module parking_tb;
    reg        clk, reset;
    reg        ir_entry, ir_exit;
    reg  [3:0] ir_slot;
    reg  [4:0] btn;
    wire [6:0] seg;
    wire [3:0] an, slot_leds;
    wire       gate_led, full_led;

    top uut(
        .clk(clk), .reset(reset),
        .ir_entry(ir_entry), .ir_exit(ir_exit),
        .ir_slot(ir_slot), .btn(btn),
        .seg(seg), .an(an),
        .slot_leds(slot_leds), .gate_led(gate_led), .full_led(full_led)
    );

    initial clk = 0;
    always #5 clk = ~clk;   // 100 MHz ? 10 ns period

    // ?? Pulse entry IR (SW0) ?????????????????????????????????
    task entry_event;
        begin ir_entry = 1; #20; ir_entry = 0; end
    endtask

    // ?? Enter 4-bit one-hot key then pulse confirm (SW10) ????
    // With SIMULATION tick every 10 cycles, S_SHOW_KEY takes
    // 4×10 = 40 cycles = 400 ns.  Call wait_show_key before
    // entering the key.
    task enter_key;
        input [3:0] k;
        begin
            btn[3:0] = k; #30;    // settle key switches
            btn[4]   = 1; #20;    // flip confirm ON  (rising edge)
            btn[4]   = 0; #20;    // flip confirm OFF
        end
    endtask

    // ?? Wait for S_SHOW_KEY display period to expire ?????????
    // KEY_DISPLAY_TIME=4 ticks × 10 cycles + margin
    task wait_show_key;
        begin repeat(55) @(posedge clk); end
    endtask

    // ?? Car leaves a slot ????????????????????????????????????
    task car_leaves;
        input [1:0] s;
        begin ir_slot[s] = 0; end
    endtask

    task wait_cycles;
        input [9:0] n;
        begin repeat(n) @(posedge clk); end
    endtask

    initial begin
        reset = 1; ir_entry = 0; ir_exit = 0;
        ir_slot = 4'b0000; btn = 5'b00000;
        #40; reset = 0; #20;

        $display("=== Parking System v3 Testbench (switch-only key, bugs fixed) ===");

        // ?? Car 1: slot 0 ? key = 4'b0001 (SW6) ?????????????
        $display("[%0t] Car 1 arrives", $time);
        entry_event;
        wait_show_key;                            // wait through S_SHOW_KEY
        $display("[%0t] Car 1: enter correct key 4'b0001", $time);
        enter_key(4'b0001);
        wait_cycles(10);
        ir_slot[0] = 1;                           // car physically in slot
        $display("[%0t] ir_slot[0]=1, timer running", $time);
        wait_cycles(50);

        // ?? Car 2: slot 1 ? key = 4'b0010 (SW7) ?????????????
        $display("[%0t] Car 2 arrives", $time);
        entry_event;
        wait_show_key;
        $display("[%0t] Car 2: enter correct key 4'b0010", $time);
        enter_key(4'b0010);
        wait_cycles(10);
        ir_slot[1] = 1;
        $display("[%0t] ir_slot[1]=1", $time);
        wait_cycles(60);

        // ?? Wrong key demo ????????????????????????????????????
        $display("[%0t] Car 3 arrives", $time);
        entry_event;
        wait_show_key;
        $display("[%0t] Car 3: WRONG key 4'b1111", $time);
        enter_key(4'b1111);
        wait_cycles(30);                          // S_KEY_ERR (2 ticks = 20 cycles)
        $display("[%0t] Car 3: correct key 4'b0100 (slot 2)", $time);
        enter_key(4'b0100);
        wait_cycles(10);
        ir_slot[2] = 1;
        $display("[%0t] ir_slot[2]=1", $time);
        wait_cycles(40);

        // ?? Car 1 leaves ??????????????????????????????????????
        $display("[%0t] Car 1 leaves slot 0", $time);
        car_leaves(2'd0);
        // Wait: S_PROCESS_EXIT(1) + S_CALC_TOLL(1) +
        //       S_SHOW_TOLL_CUR(5×10=50) + S_SHOW_TOLL_CUM(50) +
        //       S_OPEN_EXIT(3×10=30) + margin
        wait_cycles(180);
        $display("[%0t] After Car1 exit: slot_leds=%b gate=%b",
                 $time, slot_leds, gate_led);

        // ?? Car 2 leaves ??????????????????????????????????????
        $display("[%0t] Car 2 leaves slot 1", $time);
        car_leaves(2'd1);
        wait_cycles(180);
        $display("[%0t] After Car2 exit: slot_leds=%b", $time, slot_leds);

        // ?? Car 3 leaves ??????????????????????????????????????
        $display("[%0t] Car 3 leaves slot 2", $time);
        car_leaves(2'd2);
        wait_cycles(180);

        // ?? Fill all 4 slots ??????????????????????????????????
        entry_event; wait_show_key; enter_key(4'b0001); wait_cycles(10); ir_slot[0]=1; wait_cycles(10);
        entry_event; wait_show_key; enter_key(4'b0010); wait_cycles(10); ir_slot[1]=1; wait_cycles(10);
        entry_event; wait_show_key; enter_key(4'b0100); wait_cycles(10); ir_slot[2]=1; wait_cycles(10);
        entry_event; wait_show_key; enter_key(4'b1000); wait_cycles(10); ir_slot[3]=1; wait_cycles(10);
        $display("[%0t] All 4 slots full: slot_leds=%b", $time, slot_leds);

        // ?? 5th car ? FULL ????????????????????????????????????
        entry_event;
        wait_cycles(15);
        $display("[%0t] Car 5 attempt: full_led=%b (expect 1)", $time, full_led);

        #500;
        $display("=== Simulation Complete ===");
        $finish;
    end
endmodule

## ============================================================
## Car Parking and Toll Management System v3 - Basys3 Constraints
## CSE 4224 DSD Lab - KUET
## ALL INPUTS VIA SWITCHES (no push-buttons for key/confirm)
##
## Switch layout (top view, left=SW0):
##   SW0  : ir_entry      (pulse ON?OFF = car arrives at gate)
##   SW1  : ir_exit       (reserved, not used by FSM)
##   SW2  : ir_slot[0]    (ON = car physically in slot 0)
##   SW3  : ir_slot[1]
##   SW4  : ir_slot[2]
##   SW5  : ir_slot[3]
##   SW6  : key 1
##   SW7  : key 2
##   SW8  : key 3
##   SW9  : key 4
##   SW10 : key 5
##   SW11 : key 6
##   SW12 : key 7
##   SW13 : key 8
##   SW14 : confirm (flip UP to confirm entered key,
##                   flip DOWN to reset for next use)
##
## Reset: BTNC (centre button, active HIGH)
##
## Driver procedure:
##   1. Flip SW0 UP then DOWN  ? entry_pulse fires
##   2. Display shows key info for ~4 s
##   3. Flip ONE of SW6-SW13 matching the displayed hex key ON
##   4. Flip SW14 UP (rising edge = confirm)
##   5. Gate LED (LED4) turns ON; move car to slot; flip
##      the slot switch (SW2-SW5) ON
##   6. When leaving: flip slot switch OFF ? exit processing
##   7. Toll displays; exit gate LED opens then closes
## ============================================================

## ?? Clock ????????????????????????????????????????????????????
set_property PACKAGE_PIN W5 [get_ports clk]
    set_property IOSTANDARD LVCMOS33 [get_ports clk]
    create_clock -add -name sys_clk_pin -period 10.00 \
                 -waveform {0 5} [get_ports clk]

## ?? Reset (BTNC) ?????????????????????????????????????????????
set_property PACKAGE_PIN U18 [get_ports reset]
    set_property IOSTANDARD LVCMOS33 [get_ports reset]

## ?? IR Sensor Inputs (Switches SW0-SW5) ?????????????????????

## SW0 - Entry gate IR  (HIGH = car waiting at entry)
set_property PACKAGE_PIN V17 [get_ports ir_entry]
    set_property IOSTANDARD LVCMOS33 [get_ports ir_entry]

## SW1 - Exit gate (reserved for future; not used in v3 FSM)
set_property PACKAGE_PIN V16 [get_ports ir_exit]
    set_property IOSTANDARD LVCMOS33 [get_ports ir_exit]

## SW2 - Slot 0 sensor (HIGH = car physically in slot 0)
set_property PACKAGE_PIN W16 [get_ports {ir_slot[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {ir_slot[0]}]

## SW3 - Slot 1 sensor
set_property PACKAGE_PIN W17 [get_ports {ir_slot[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {ir_slot[1]}]

## SW4 - Slot 2 sensor
set_property PACKAGE_PIN W15 [get_ports {ir_slot[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {ir_slot[2]}]

## SW5 - Slot 3 sensor
set_property PACKAGE_PIN V15 [get_ports {ir_slot[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {ir_slot[3]}]

## ?? Key Input Switches (SW6-SW13) ????????????????????????????
## One-hot encoding: flip exactly ONE switch for the displayed key.
## SW6=1, SW7=2, SW8=3, SW9=4, SW10=5, SW11=6, SW12=7, SW13=8

## SW6 - key 1
set_property PACKAGE_PIN W14 [get_ports {btn[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {btn[0]}]

## SW7 - key 2
set_property PACKAGE_PIN W13 [get_ports {btn[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {btn[1]}]

## SW8 - key 3
set_property PACKAGE_PIN V2 [get_ports {btn[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {btn[2]}]

## SW9 - key 4
set_property PACKAGE_PIN T3 [get_ports {btn[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {btn[3]}]

## SW10 - key 5
set_property PACKAGE_PIN T2 [get_ports {btn[4]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {btn[4]}]

## SW11 - key 6
set_property PACKAGE_PIN R3 [get_ports {btn[5]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {btn[5]}]

## SW12 - key 7
set_property PACKAGE_PIN W2 [get_ports {btn[6]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {btn[6]}]

## SW13 - key 8
set_property PACKAGE_PIN U1 [get_ports {btn[7]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {btn[7]}]

## ?? Confirm Switch (SW14) ????????????????????????????????????
## Flip UP to confirm the key you entered.
## A rising edge (0?1 transition) fires a one-cycle key_confirm
## pulse inside key_input.  Flip back DOWN after gate opens.
## SW14
set_property PACKAGE_PIN T1 [get_ports {btn[8]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {btn[8]}]

## ?? 7-Segment Display - Segment Pins (active-low, shared) ????
set_property PACKAGE_PIN W7 [get_ports {seg[6]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[6]}]
set_property PACKAGE_PIN W6 [get_ports {seg[5]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[5]}]
set_property PACKAGE_PIN U8 [get_ports {seg[4]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[4]}]
set_property PACKAGE_PIN V8 [get_ports {seg[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[3]}]
set_property PACKAGE_PIN U5 [get_ports {seg[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[2]}]
set_property PACKAGE_PIN V5 [get_ports {seg[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[1]}]
set_property PACKAGE_PIN U7 [get_ports {seg[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[0]}]

## ?? 7-Segment Display - Anode Control (active-low) ???????????
set_property PACKAGE_PIN U2 [get_ports {an[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {an[0]}]
set_property PACKAGE_PIN U4 [get_ports {an[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {an[1]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]
set_property PACKAGE_PIN W4 [get_ports {an[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]

## ?? Slot Status LEDs (LED0-LED3) ?????????????????????????????
## ON = slot is occupied (logical register OR physical IR sensor)
set_property PACKAGE_PIN U16 [get_ports {slot_leds[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {slot_leds[0]}]
set_property PACKAGE_PIN E19 [get_ports {slot_leds[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {slot_leds[1]}]
set_property PACKAGE_PIN U19 [get_ports {slot_leds[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {slot_leds[2]}]
set_property PACKAGE_PIN V19 [get_ports {slot_leds[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {slot_leds[3]}]

## ?? Gate LED (LED4) - ON = gate currently open ???????????????
set_property PACKAGE_PIN W18 [get_ports gate_led]
    set_property IOSTANDARD LVCMOS33 [get_ports gate_led]

## ?? Full Indicator (LED15) - ON = all 4 slots occupied ???????
set_property PACKAGE_PIN L1 [get_ports full_led]
    set_property IOSTANDARD LVCMOS33 [get_ports full_led]

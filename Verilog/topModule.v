module multiModeSystem(
    input clk,
    input [15:0] sw,
    input btnU, btnR, btnD, btnL, btnC,
    output [6:0] seg,
    output dp,
    output [3:0] an,
    output [15:0] led
);

    reg [1:0] active_mode = 2'b00;
    wire mode_pulse;
    buttonPulse MODE(clk, btnC, mode_pulse);

    always @(posedge clk) if (mode_pulse) active_mode <= sw[15:14];

    wire [3:0] buttons_clock, buttons_alarm, buttons_stopwatch, buttons_timer;

    assign buttons_clock     = {btnL,btnD,btnR,btnU} & {4{active_mode == 2'b00}};
    assign buttons_alarm     = {btnL,btnD,btnR,btnU} & {4{active_mode == 2'b01}};
    assign buttons_stopwatch = {btnL,btnD,btnR,btnU} & {4{active_mode == 2'b10}};
    assign buttons_timer     = {btnL,btnD,btnR,btnU} & {4{active_mode == 2'b11}};

    wire [6:0] seg_clock, seg_alarm, seg_stopwatch, seg_timer;
    wire dp_clock, dp_alarm, dp_stopwatch, dp_timer;
    wire [3:0] an_clock, an_alarm, an_stopwatch, an_timer;

    wire [7:0] current_hours, current_minutes;
    wire tick, min_tick;
    wire alarm_out, timer_out;

    digitalClock DC(
        .clk(clk),
        .sw(sw),
        .btnU(buttons_clock[0]),
        .btnR(buttons_clock[1]),
        .btnD(buttons_clock[2]),
        .btnL(buttons_clock[3]),
        .seg(seg_clock),
        .dp(dp_clock),
        .an(an_clock),
        .hours(current_hours),
		.minutes(current_minutes),
        .tick(tick),
        .min_tick(min_tick)
    );

    alarmClock AC(
        .clk(clk),
        .sw(sw),
        .btnU(buttons_alarm[0]),
        .btnR(buttons_alarm[1]),
        .btnD(buttons_alarm[2]),
        .btnL(buttons_alarm[3]),
        .current_hours(current_hours),
        .current_minutes(current_minutes),
        .tick(tick),
        .min_tick(min_tick),
        .seg(seg_alarm),
        .dp(dp_alarm),
        .an(an_alarm),
        .alarm_out(alarm_out)
    );

    stopWatch SW(
        .clk(clk),
        .sw(sw),
        .btnU(buttons_stopwatch[0]),
        .btnR(buttons_stopwatch[1]),
        .btnD(buttons_stopwatch[2]),
        .btnL(buttons_stopwatch[3]),
        .seg(seg_stopwatch),
        .dp(dp_stopwatch),
        .an(an_stopwatch)
    );

    timer TM(
        .clk(clk),
        .sw(sw),
        .btnU(buttons_timer[0]),
        .btnR(buttons_timer[1]),
        .btnD(buttons_timer[2]),
        .btnL(buttons_timer[3]),
        .seg(seg_timer),
        .dp(dp_timer),
        .an(an_timer),
        .timer_out(timer_out)
    );

    assign seg = active_mode == 2'b00 ? seg_clock :
                 active_mode == 2'b01 ? seg_alarm :
                 active_mode == 2'b10 ? seg_stopwatch : seg_timer;

    assign dp = active_mode == 2'b00 ? dp_clock :
                active_mode == 2'b01 ? dp_alarm :
                active_mode == 2'b10 ? dp_stopwatch : dp_timer;

    assign an = active_mode == 2'b00 ? an_clock :
                active_mode == 2'b01 ? an_alarm :
                active_mode == 2'b10 ? an_stopwatch : an_timer;

    alert AL(
        .clk(clk),
        .flash(alarm_out | timer_out),
        .led(led)
    );

endmodule
module timer(
    input clk,
    input [15:0] sw,
    input btnU, btnR, btnD, btnL,
    output [6:0] seg,
    output dp,
    output [3:0] an,
    output timer_out
);

    wire load_mmss, load_hhmm, start_pause, reset;
    wire [7:0] hours, minutes, seconds;
    wire [15:0] display_data;
    wire running, valid, tick;

    buttonPulse B1(clk, btnU, load_mmss);
    buttonPulse B2(clk, btnR, load_hhmm);
    buttonPulse B3(clk, btnD, start_pause);
    buttonPulse B4(clk, btnL, reset);

    countdownCounter CC(
        .clk(clk),
        .load_mmss(load_mmss),
        .load_hhmm(load_hhmm),
        .start_pause(start_pause),
        .reset(reset),
        .data(sw),
        .hours(hours),
        .minutes(minutes),
        .seconds(seconds),
        .running(running),
        .valid(valid),
        .tick(tick),
        .timer_out(timer_out)
    );

    assign display_data = sw[15] ? {hours, minutes} : {minutes, seconds};

    sevenSegmentDisplay SSD(
        .clk(clk),
        .valid(valid),
        .tick(tick),
        .data(display_data),
        .colon_enable(1'b1),
        .steady_dp(~running),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

endmodule
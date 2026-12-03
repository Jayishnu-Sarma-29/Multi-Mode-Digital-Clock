module digitalClock(
    input clk,
    input [15:0] sw,
    input btnU, btnR, btnD, btnL,
    output [6:0] seg,
    output dp,
    output [3:0] an,
	output [7:0] hours, minutes,
	output tick, min_tick
);

    wire load_mmss, load_hhmm, load_ddmm, load_yyyy;
    wire [7:0] seconds, day, month;
    wire [15:0] year;
    wire day_tick, time_valid, date_valid;
    wire [15:0] display_data;
    wire colon_enable, steady_dp, display_valid;

    buttonPulse B1(clk, btnU, load_mmss);
    buttonPulse B2(clk, btnR, load_hhmm);
    buttonPulse B3(clk, btnD, load_ddmm);
    buttonPulse B4(clk, btnL, load_yyyy);

	timeCounter TC(
		.clk(clk),
		.load_hhmm(load_hhmm),
		.load_mmss(load_mmss),
		.data(sw),
		.hours(hours),
		.minutes(minutes),
		.seconds(seconds),
		.day_tick(day_tick),
		.valid(time_valid),
		.tick(tick),
		.min_tick(min_tick)
	);

    dateCounter DC(
        .clk(clk),
        .day_tick(day_tick),
        .load_ddmm(load_ddmm),
        .load_yyyy(load_yyyy),
        .data(sw),
        .day(day),
        .month(month),
        .year(year),
        .valid(date_valid)
    );

    assign display_data =
        sw[15:14] == 2'b00 ? {minutes,seconds} :
        sw[15:14] == 2'b01 ? {hours,minutes} :
        sw[15:14] == 2'b10 ? {day,month} : year;

    assign display_valid = (sw[15:14] == 2'b00 || sw[15:14] == 2'b01) ? time_valid : date_valid;

    assign colon_enable = (sw[15:14] != 2'b11);
    assign steady_dp = (sw[15:14] == 2'b10);

    sevenSegmentDisplay SSD(
        .clk(clk),
        .valid(display_valid),
        .tick(tick),
        .data(display_data),
        .colon_enable(colon_enable),
        .steady_dp(steady_dp),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

endmodule
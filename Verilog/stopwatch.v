module stopWatch(
    input clk,
    input [15:0] sw,
    input btnU, btnR, btnD, btnL,
    output [6:0] seg,
    output dp,
    output [3:0] an
);

    wire start_stop, reset, lap, resume;
    wire [7:0] minutes, seconds, centiseconds;
    wire [7:0] display_minutes, display_seconds, display_centiseconds;
    wire [15:0] display_data;
    wire running, lap_active, lap_valid, tick;

    buttonPulse B1(clk, btnU, start_stop);
    buttonPulse B2(clk, btnR, reset);
    buttonPulse B3(clk, btnD, lap);
    buttonPulse B4(clk, btnL, resume);

    stopwatchTimer ST(
        .clk(clk),
        .start_stop(start_stop),
        .reset(reset),
        .minutes(minutes),
        .seconds(seconds),
        .centiseconds(centiseconds),
        .running(running),
		.tick(tick)
    );

    lapRegister LR(
        .clk(clk),
        .lap(lap),
        .resume(resume),
        .reset(reset),
        .minutes(minutes),
        .seconds(seconds),
        .centiseconds(centiseconds),
        .display_minutes(display_minutes),
        .display_seconds(display_seconds),
        .display_centiseconds(display_centiseconds),
        .lap_active(lap_active),
        .lap_valid(lap_valid)
    );

    assign display_data = sw[15] ? {display_minutes, display_seconds} : {display_seconds, display_centiseconds};

    sevenSegmentDisplay SSD(
        .clk(clk),
		.valid(1'b1),
		.tick(tick),
        .data(display_data),
        .colon_enable(sw[15]),
        .steady_dp(~sw[15] | ~running),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

endmodule

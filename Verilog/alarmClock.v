module alarmClock(
    input clk,
    input [15:0] sw,
    input btnU, btnR, btnD, btnL,
    input [7:0] current_hours, current_minutes,
    input tick, min_tick,
    output [6:0] seg,
    output dp,
    output [3:0] an,
    output alarm_out
);

    wire load_alarm, stop_alarm, toggle_remaining, toggle_current;
    wire [7:0] alarm_hours, alarm_minutes;
    wire [7:0] remaining_hours, remaining_minutes;
    wire [15:0] display_data;

    reg show_current = 1, show_remaining = 0;

    buttonPulse B1(clk, btnU, load_alarm);
    buttonPulse B2(clk, btnR, stop_alarm);
    buttonPulse B3(clk, btnD, toggle_remaining);
    buttonPulse B4(clk, btnL, toggle_current);

    always @(posedge clk) begin
        if (toggle_current) begin show_current <= ~show_current; show_remaining <= 0; end
        else if (toggle_remaining && !show_current) show_remaining <= ~show_remaining;
    end

    alarmController AC(
        .clk(clk),
        .min_tick(min_tick),
        .load_alarm(load_alarm),
        .stop_alarm(stop_alarm),
        .data(sw),
        .current_hours(current_hours),
        .current_minutes(current_minutes),
        .alarm_hours(alarm_hours),
        .alarm_minutes(alarm_minutes),
        .remaining_hours(remaining_hours),
        .remaining_minutes(remaining_minutes),
        .alarm_out(alarm_out)
    );

    assign display_data = show_current ? {current_hours, current_minutes} :
                          show_remaining ? {remaining_hours, remaining_minutes} :
                          {alarm_hours, alarm_minutes};

    sevenSegmentDisplay SSD(
        .clk(clk),
        .valid(1'b1),
        .tick(tick),
        .data(display_data),
        .colon_enable(1'b1),
        .steady_dp(~show_current & ~show_remaining),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

endmodule
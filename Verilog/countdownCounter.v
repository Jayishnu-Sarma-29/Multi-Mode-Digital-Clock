module countdownCounter(
    input clk, load_mmss, load_hhmm, start_pause, reset,
    input [15:0] data,
    output reg [7:0] hours = 0, minutes = 0, seconds = 0,
    output reg running = 0, timer_out = 0,
	output valid, tick
);

    reg [7:0] stored_hours = 0, stored_minutes = 0, stored_seconds = 0;
    reg [26:0] count = 0;

    assign tick = (count == 27'd99_999_999);

    assign valid = hours[7:4] <= 9 && hours[3:0] <= 9 && minutes[7:4] <= 5 && minutes[3:0] <= 9 && seconds[7:4] <= 5 && seconds[3:0] <= 9;

    always @(posedge clk) begin
        if (load_mmss) begin
            hours <= 0; minutes <= data[15:8]; seconds <= data[7:0];
            stored_hours <= 0; stored_minutes <= data[15:8]; stored_seconds <= data[7:0];
            running <= 0; count <= 0; timer_out <= 0;
        end
        else if (load_hhmm) begin
            hours <= data[15:8]; minutes <= data[7:0];
			stored_hours <= data[15:8]; stored_minutes <= data[7:0];
            running <= 0; count <= 0; timer_out <= 0;
        end
        else if (reset) begin
            hours <= stored_hours; minutes <= stored_minutes; seconds <= stored_seconds;
            running <= 0; count <= 0; timer_out <= 0;
        end
        else if (start_pause) begin
			count <= 0;
            if (running) begin running <= 0; timer_out <= 0; end
            else if ({hours, minutes, seconds} != 48'd0) running <= 1;            
        end
        else if (running && valid) begin
            if (tick) begin
                count <= 0;
                if ({hours, minutes, seconds} == 48'd1) timer_out <= 1;
                if ({hours, minutes, seconds} == 48'd0) begin hours <= 0; minutes <= 0; seconds <= 0; end
                else if (seconds == 8'h00) begin
                    seconds <= 8'h59;
                    if (minutes == 8'h00) begin
                        minutes <= 8'h59;
                        if (hours[3:0] == 0) hours <= {hours[7:4] - 1'b1, 4'd9};
                        else hours <= {hours[7:4], hours[3:0] - 1'b1};
                    end
                    else minutes <= minutes[3:0] == 0 ? {minutes[7:4] - 1'b1, 4'd9} : {minutes[7:4], minutes[3:0] - 1'b1};
                end
                else seconds <= seconds[3:0] == 0 ? {seconds[7:4] - 1'b1, 4'd9} : {seconds[7:4], seconds[3:0] - 1'b1};
            end
            else count <= count + 1'b1;
        end
        else count <= 0;
    end

endmodule

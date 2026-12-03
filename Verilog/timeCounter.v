module timeCounter(
    input clk, load_hhmm, load_mmss,
    input [15:0] data,
    output reg [7:0] hours = 0, minutes = 0, seconds = 0,
    output wire day_tick, valid, tick, min_tick
);

    reg [26:0] count = 0;
	assign min_tick = tick && seconds == 8'h59;
    assign tick = (count == 27'd99_999_999);
    always @(posedge clk)
        if (tick) count <= 0;
        else count <= count + 1'b1;
	
	assign valid = hours[7:4] <= 2 && hours[3:0] <= 9 && (hours[7:4] < 2 || hours[3:0] <= 3) && minutes[7:4] <= 5 && minutes[3:0] <= 9 
				   && seconds[7:4] <= 5 && seconds[3:0] <= 9;
	assign day_tick = tick && hours == 8'h23 && minutes == 8'h59 && seconds == 8'h59;

    always @(posedge clk) begin
        if (load_mmss) begin hours <= 0; minutes <= data[15:8]; seconds <= data[7:0]; end
        else if (load_hhmm) begin hours <= data[15:8]; minutes <= data[7:0]; end
        else if (tick && valid) begin
            if (seconds == 8'h59) begin
                seconds <= 0;
                if (minutes == 8'h59) begin
                    minutes <= 0;
                    if (hours == 8'h23) hours <= 0;
                    else hours <= hours[3:0] == 9 ? {hours[7:4]+1'b1,4'd0} : {hours[7:4],hours[3:0]+1'b1};
                end
                else minutes <= minutes[3:0] == 9 ? {minutes[7:4]+1'b1,4'd0} : {minutes[7:4],minutes[3:0]+1'b1};
            end
            else seconds <= seconds[3:0] == 9 ?{seconds[7:4]+1'b1,4'd0} : {seconds[7:4],seconds[3:0]+1'b1};
        end
    end

endmodule

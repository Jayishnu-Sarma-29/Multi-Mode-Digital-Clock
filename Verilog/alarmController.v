module alarmController(
    input clk, min_tick, load_alarm, stop_alarm,
    input [15:0] data,
    input [7:0] current_hours, current_minutes,
    output reg [7:0] alarm_hours = 0, alarm_minutes = 0,
	output reg [7:0] remaining_hours = 0, remaining_minutes = 0,
    output reg alarm_out = 0
);

    reg enabled = 0;
	integer current_total, alarm_total, remaining_total;
    wire valid = data[15:12] <= 2 && data[11:8] <= 9 && (data[15:12] < 2 || data[11:8] <= 3) && data[7:4] <= 5 && data[3:0] <= 9;

    always @(posedge clk) begin
        if (load_alarm && valid) begin 
			alarm_hours <= data[15:8]; alarm_minutes <= data[7:0]; 
			enabled <= 1; alarm_out <= 0; end
        else if (stop_alarm) begin enabled <= 0; alarm_out <= 0; end
		else if (alarm_out && min_tick) begin
			alarm_out <= 0;
			if (alarm_minutes[3:0] >= 5) begin
				alarm_minutes[3:0] <= alarm_minutes[3:0] - 4'd5;
				if (alarm_minutes[7:4] == 5) begin
					alarm_minutes[7:4] <= 0;
					alarm_hours <= alarm_hours == 8'h23 ? 8'h00 :
								   alarm_hours[3:0] == 9 ? {alarm_hours[7:4] + 1'b1, 4'd0} : {alarm_hours[7:4], alarm_hours[3:0] + 1'b1};
				end
				else alarm_minutes[7:4] <= alarm_minutes[7:4] + 1'b1;
			end
			else alarm_minutes[3:0] <= alarm_minutes[3:0] + 4'd5;
		end
        else if (enabled && current_hours == alarm_hours && current_minutes == alarm_minutes) alarm_out <= 1;
    end
	
	always @(*) begin
		if (enabled) begin
			current_total = (current_hours[7:4]*10 + current_hours[3:0])*60 + current_minutes[7:4]*10 + current_minutes[3:0];
			alarm_total = (alarm_hours[7:4]*10 + alarm_hours[3:0])*60 + alarm_minutes[7:4]*10 + alarm_minutes[3:0];
			remaining_total = alarm_total >= current_total ? alarm_total - current_total : 1440 - current_total + alarm_total;
			remaining_hours = ((remaining_total / 60) / 10)*16 + ((remaining_total / 60) % 10);
			remaining_minutes = ((remaining_total % 60) / 10)*16 + ((remaining_total % 60) % 10);
		end
		else begin current_total = 0; alarm_total = 0; remaining_total = 0; remaining_hours = 0; remaining_minutes = 0; end
    end
	
endmodule
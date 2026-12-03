module stopwatchTimer(
    input clk, start_stop, reset,
    output reg [7:0] minutes = 0,
    output reg [7:0] seconds = 0,
    output reg [7:0] centiseconds = 0,
    output reg running = 0,
	output wire tick
);

    reg [19:0] count = 0;
	
	reg [26:0] sec_count = 0;
	assign tick = (sec_count == 27'd99_999_999);
	always @(posedge clk) begin
		if (tick) sec_count <= 0;
		else sec_count <= sec_count + 1'b1;
	end

    always @(posedge clk) begin
        if (reset) begin count <= 0; minutes <= 0; seconds <= 0; centiseconds <= 0; running <= 0; end
        else begin
            if (start_stop) running <= ~running;

            if (running) begin
                if (count == 20'd999999) begin
                    count <= 0;
                    if (centiseconds == 8'h99) begin
                        centiseconds <= 0;
                        if (seconds == 8'h59) begin
                            seconds <= 0;
                            if (minutes == 8'h99) minutes <= 0;
                            else minutes <= minutes[3:0] == 9 ? {minutes[7:4] + 1'b1, 4'd0} : {minutes[7:4], minutes[3:0] + 1'b1};
                        end						
                        else seconds <= seconds[3:0] == 9 ? {seconds[7:4] + 1'b1, 4'd0} : {seconds[7:4], seconds[3:0] + 1'b1};
                    end
                    else centiseconds <= centiseconds[3:0] == 9 ? {centiseconds[7:4] + 1'b1, 4'd0} : {centiseconds[7:4], centiseconds[3:0] + 1'b1};
                end
                else count <= count + 1'b1;
            end
            else count <= 0;
        end
    end

endmodule

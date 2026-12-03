module lapRegister(
    input clk, lap, resume, reset,
    input [7:0] minutes, seconds, centiseconds,
    output reg [7:0] display_minutes = 0,
    output reg [7:0] display_seconds = 0,
    output reg [7:0] display_centiseconds = 0,
    output reg lap_active = 0,
    output reg lap_valid = 0
);

    reg [7:0] lap_minutes = 0;
    reg [7:0] lap_seconds = 0;
    reg [7:0] lap_centiseconds = 0;


	always @(posedge clk) begin
		if (reset) begin lap_active <= 0; lap_valid <= 0; lap_minutes <= 0; lap_seconds <= 0; lap_centiseconds <= 0; end
		else begin
			if (lap) begin lap_minutes <= minutes; lap_seconds <= seconds; lap_centiseconds <= centiseconds; lap_valid <= 1; lap_active <= 1; end
			else if (resume && lap_valid) lap_active <= ~lap_active;
		end
	end


    always @(*) begin
        if (lap_active && lap_valid) begin display_minutes = lap_minutes; display_seconds = lap_seconds; display_centiseconds = lap_centiseconds; end
        else begin display_minutes = minutes; display_seconds = seconds; display_centiseconds = centiseconds; end
    end

endmodule
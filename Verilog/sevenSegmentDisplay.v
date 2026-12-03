module sevenSegmentDisplay(
    input clk,
    input valid,
    input tick,
    input [15:0] data,
    input colon_enable, steady_dp,
    output reg [6:0] seg,
    output reg dp,
    output reg [3:0] an
);

    reg [17:0] refresh = 0;
    reg [25:0] blink = 0;
    reg colon = 1;
    reg [3:0] digit;

    always @(posedge clk) begin
        refresh <= refresh + 1'b1;
        if (tick) begin blink <= 0; colon <= 1; end
        else if (blink == 26'd59_999_999) begin blink <= 0; colon <= 0; end
		else blink <= blink + 1'b1;
    end

    always @(*) begin
        case(refresh[17:16])
            2'b00: begin digit = data[3:0];   an = 4'b1110; end
            2'b01: begin digit = data[7:4];   an = 4'b1101; end
            2'b10: begin digit = data[11:8];  an = 4'b1011; end
            2'b11: begin digit = data[15:12]; an = 4'b0111; end
        endcase
		if (!valid) seg = 7'b0111111;
        else case(digit)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b0111111;
        endcase

		if (refresh[17:16] == 2'b10 && (steady_dp || (colon_enable && colon))) dp = 1'b0;
		else dp = 1'b1;
    end

endmodule
module dateCounter(
    input clk, day_tick, load_ddmm, load_yyyy,
    input [15:0] data,
    output reg [7:0] day = 8'h01, month = 8'h01,
    output reg [15:0] year = 16'h2026,
    output wire valid
);

	wire [13:0] y = year[15:12]*14'd1000 + year[11:8]*14'd100 + year[7:4]*14'd10 + year[3:0];
	wire leap = (y % 400 == 0) || (y % 4 == 0 && y % 100 != 0);

    wire bcd_valid = day[7:4] <= 3 && day[3:0] <= 9 && month[7:4] <= 1 && month[3:0] <= 9 
					 && year[15:12] <= 9 && year[11:8] <= 9 && year[7:4] <= 9 && year[3:0] <= 9;

    assign valid = bcd_valid && y > 0 && day > 0 && month >= 8'h01 && month <= 8'h12 &&
                   day <= (month == 8'h02 ? (leap ? 8'h29 : 8'h28) : (month == 8'h04 || month == 8'h06 || month == 8'h09 || month == 8'h11) ? 8'h30 : 8'h31);

    always @(posedge clk) begin
        if (load_ddmm) begin day <= data[15:8]; month <= data[7:0]; end
        else if (load_yyyy) year <= data;

        else if (day_tick && valid) begin
            case(month)

                8'h01, 8'h03, 8'h05, 8'h07, 8'h08, 8'h10, 8'h12:
                    if (day == 8'h31) begin
                        day <= 8'h01;
                        if (month == 8'h12) begin
                            month <= 8'h01;
                            if (year == 16'h9999) year <= 16'h0001;
                            else if (year[3:0] != 9) year <= {year[15:4],year[3:0]+1'b1};
                            else if (year[7:4] != 9) year <= {year[15:8],year[7:4]+1'b1,4'd0};
                            else if (year[11:8] != 9) year <= {year[15:12],year[11:8]+1'b1,8'h00};
                            else year <= {year[15:12]+1'b1,12'h000};
                        end
                        else month <= month[3:0] == 9 ? {month[7:4]+1'b1,4'd0} : {month[7:4],month[3:0]+1'b1};
                    end
                    else day <= day[3:0] == 9 ? {day[7:4]+1'b1,4'd0} : {day[7:4],day[3:0]+1'b1};

                8'h04, 8'h06, 8'h09, 8'h11:
                    if (day == 8'h30) begin day <= 8'h01; month <= month[3:0] == 9 ? {month[7:4]+1'b1,4'd0} : {month[7:4],month[3:0]+1'b1}; end
                    else day <= day[3:0] == 9 ? {day[7:4]+1'b1,4'd0} : {day[7:4],day[3:0]+1'b1};

                8'h02:
                    if (day == (leap ? 8'h29 : 8'h28)) begin day <= 8'h01; month <= 8'h03; end
                    else day <= day[3:0] == 9 ? {day[7:4]+1'b1,4'd0} : {day[7:4],day[3:0]+1'b1};

            endcase
        end
    end

endmodule
module buttonPulse(input clk, button, output reg pulse = 0);
    reg s1 = 0, s2 = 0, stable = 0;
    reg [19:0] count = 0;
    always @(posedge clk) begin
        s1 <= button; s2 <= s1; pulse <= 0;
        if (s2 == stable) count <= 0;
        else if (count == 999999) begin
            count <= 0; stable <= s2;
            if (s2) pulse <= 1;
        end
        else count <= count + 1'b1;
    end
endmodule
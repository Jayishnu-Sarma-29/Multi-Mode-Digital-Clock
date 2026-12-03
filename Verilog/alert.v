module alert(
    input clk, flash,
    output reg [15:0] led = 0
);
    reg [23:0] count = 0;
    reg blink = 0;
    always @(posedge clk) begin
        if (flash) begin
            if (count == 24'd9_999_999) begin count <= 0; blink <= ~blink; end
            else count <= count + 1'b1;
            led <= {16{blink}};
        end
        else begin count <= 0; blink <= 0; led <= 0; end
    end
endmodule
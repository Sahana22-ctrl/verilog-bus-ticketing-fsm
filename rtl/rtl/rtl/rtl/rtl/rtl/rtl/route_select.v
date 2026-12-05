`timescale 1ns / 1ps

module route_select(
    input clk,
    input reset,
    input [2:0] route_in,
    output reg [2:0] route_selected
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            route_selected <= 3'd1;
        else if (route_in >= 1 && route_in <= 5)
            route_selected <= route_in;
    end

endmodule

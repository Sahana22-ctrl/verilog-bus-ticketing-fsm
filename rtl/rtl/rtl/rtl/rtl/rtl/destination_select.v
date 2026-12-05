`timescale 1ns / 1ps

module destination_select(
    input clk,
    input reset,
    input [2:0] dest_in,
    output reg [2:0] dest_selected
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            dest_selected <= 3'd0;
        else
            dest_selected <= dest_in;
    end

endmodule

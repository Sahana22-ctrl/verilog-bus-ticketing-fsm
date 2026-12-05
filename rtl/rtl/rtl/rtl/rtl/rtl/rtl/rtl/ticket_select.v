`timescale 1ns / 1ps

module ticket_select(
    input clk,
    input reset,
    input [3:0] ticket_in,
    output reg [3:0] ticket_count
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            ticket_count <= 4'd0;
        else
            ticket_count <= ticket_in;
    end

endmodule

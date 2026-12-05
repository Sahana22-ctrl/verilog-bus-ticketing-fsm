`timescale 1ns / 1ps

module bus_ticketing_system(
    input clk,
    input reset,
    input [2:0] route_in,
    input [2:0] dest_in,
    input [3:0] ticket_in,
    input [3:0] card_number,
    output [15:0] total_cost
);

    calculation_cost CC (
        .clk(clk),
        .reset(reset),
        .route_selected(route_in),
        .dest_selected(dest_in),
        .ticket_count(ticket_in),
        .card_number(card_number),
        .total_cost(total_cost)
    );

endmodule

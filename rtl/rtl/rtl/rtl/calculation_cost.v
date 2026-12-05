`timescale 1ns / 1ps

module calculation_cost(
    input clk,
    input reset,
    input [3:0] route_selected,
    input [5:0] dest_selected,
    input [3:0] ticket_count,
    input [3:0] card_number,
    output reg [15:0] total_cost
);

    reg [15:0] base_fare;
    reg [15:0] discount;
    reg [3:0] multiplier;

    always @(*) begin
        case (route_selected)
            1: multiplier = 1;
            2: multiplier = 2;
            3: multiplier = 3;
            4: multiplier = 2;
            5: multiplier = 1;
            default: multiplier = 1;
        endcase
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            total_cost <= 0;
        end else begin
            base_fare = (dest_selected + 1) * multiplier * ticket_count;

            case (card_number)
                1: discount = base_fare * 20 / 100;
                2: discount = base_fare * 30 / 100;
                default: discount = 0;
            endcase

            total_cost <= base_fare - discount;
        end
    end

endmodule

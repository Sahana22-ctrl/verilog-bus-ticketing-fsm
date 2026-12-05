`timescale 1ns / 1ps

module bus_ticketing_fpga_board (
    input clk,
    input reset,
    input [3:0] col,
    output [3:0] row,
    output [15:0] led,
    output [6:0] seg_total,
    output [3:0] an_total,
    output [6:0] seg_info,
    output [3:0] an_info
);

    wire [3:0] key;
    wire key_valid;
    wire [15:0] total_cost;

    reg [3:0] route_reg = 0;
    reg [5:0] dest_reg = 0;
    reg [3:0] ticket_reg = 0;
    reg [3:0] card_reg = 0;

    reg [15:0] final_cost = 0;

    reg [2:0] state;
    reg key_processed = 0;

    localparam S_ROUTE  = 0,
               S_DEST   = 1,
               S_TICKET = 2,
               S_CARD   = 3,
               S_DONE   = 4;

    // Keypad
    keypad_4x4 KP (
        .clk(clk),
        .reset(reset),
        .col(col),
        .row(row),
        .key(key),
        .valid(key_valid)
    );

    // FSM
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            route_reg <= 0;
            dest_reg <= 0;
            ticket_reg <= 0;
            card_reg <= 0;
            final_cost <= 0;
            state <= S_ROUTE;
            key_processed <= 0;
        end else begin
            if (key_valid && !key_processed) begin
                key_processed <= 1;

                case (state)
                    S_ROUTE: begin
                        if (key <= 5)
                            route_reg <= key;
                        else if (key == 4'hA)
                            state <= S_DEST;
                    end

                    S_DEST: begin
                        if (key <= 9)
                            dest_reg <= key;
                        else if (key == 4'hB)
                            state <= S_TICKET;
                    end

                    S_TICKET: begin
                        if (key <= 9)
                            ticket_reg <= key;
                        else if (key == 4'hC)
                            state <= S_CARD;
                    end

                    S_CARD: begin
                        if (key <= 2)
                            card_reg <= key;
                        else if (key == 4'hD)
                            state <= S_DONE;
                    end

                    S_DONE: begin
                        if (key == 4'hF)
                            state <= S_ROUTE;
                    end
                endcase
            end

            if (!key_valid)
                key_processed <= 0;

            // Cost only after done
            if (state == S_DONE)
                final_cost <= total_cost;
        end
    end

    // Core system
    bus_ticketing_system BTS (
        .clk(clk),
        .reset(reset),
        .route_in(route_reg),
        .dest_in(dest_reg),
        .ticket_in(ticket_reg),
        .card_number(card_reg),
        .total_cost(total_cost)
    );

    assign led = final_cost;

    // Total cost display
    seven_seg_4digit_decimal SSD_TOTAL (
        .clk(clk),
        .number(final_cost),
        .seg(seg_total),
        .an(an_total)
    );

    // Info display (Route + Destination)
    seven_seg_4digit_decimal SSD_INFO (
        .clk(clk),
        .number((route_reg * 10) + dest_reg),
        .seg(seg_info),
        .an(an_info)
    );

endmodule

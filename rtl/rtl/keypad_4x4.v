`timescale 1ns / 1ps

module keypad_4x4 (
    input clk,
    input reset,
    input [3:0] col,
    output reg [3:0] row,
    output reg [3:0] key,
    output reg valid
);

    reg [19:0] clk_div = 0;
    always @(posedge clk)
        clk_div <= clk_div + 1;

    wire scan_clk = clk_div[19];

    always @(posedge scan_clk or posedge reset) begin
        if (reset)
            row <= 4'b1110;
        else begin
            case (row)
                4'b1110: row <= 4'b1101;
                4'b1101: row <= 4'b1011;
                4'b1011: row <= 4'b0111;
                4'b0111: row <= 4'b1110;
                default: row <= 4'b1110;
            endcase
        end
    end

    reg [3:0] key_async;
    reg pressed_async;

    always @(*) begin
        pressed_async = 1;
        case ({row, col})
            8'b1110_1110: key_async = 4'h1;
            8'b1110_1101: key_async = 4'h2;
            8'b1110_1011: key_async = 4'h3;
            8'b1110_0111: key_async = 4'hA;

            8'b1101_1110: key_async = 4'h4;
            8'b1101_1101: key_async = 4'h5;
            8'b1101_1011: key_async = 4'h6;
            8'b1101_0111: key_async = 4'hB;

            8'b1011_1110: key_async = 4'h7;
            8'b1011_1101: key_async = 4'h8;
            8'b1011_1011: key_async = 4'h9;
            8'b1011_0111: key_async = 4'hC;

            8'b0111_1110: key_async = 4'hE;
            8'b0111_1101: key_async = 4'h0;
            8'b0111_1011: key_async = 4'hF;
            8'b0111_0111: key_async = 4'hD;

            default: begin
                key_async = 0;
                pressed_async = 0;
            end
        endcase
    end

    reg sync = 0, prev = 0;

    always @(posedge clk) begin
        sync <= pressed_async;
        prev <= sync;

        if (sync && !prev) begin
            key <= key_async;
            valid <= 1;
        end else begin
            valid <= 0;
        end
    end

endmodule

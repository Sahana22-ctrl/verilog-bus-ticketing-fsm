`timescale 1ns / 1ps

module seven_seg_4digit_decimal (
    input clk,
    input [15:0] number,
    output reg [6:0] seg,
    output reg [3:0] an
);

    // Refresh counter
    reg [19:0] refresh_cnt = 0;
    wire [1:0] digit_sel;

    // BCD digits
    reg [3:0] d0 = 0, d1 = 0, d2 = 0, d3 = 0;

    reg [31:0] shift_reg;
    integer i;

    // Clock divider (refresh)
    always @(posedge clk)
        refresh_cnt <= refresh_cnt + 1;

    assign digit_sel = refresh_cnt[19:18];

    // Clocked BCD conversion (Double Dabble algorithm)
    always @(posedge clk) begin
        shift_reg = 32'd0;
        shift_reg[15:0] = number;

        for (i = 0; i < 16; i = i + 1) begin
            if (shift_reg[19:16] >= 5) shift_reg[19:16] = shift_reg[19:16] + 3;
            if (shift_reg[23:20] >= 5) shift_reg[23:20] = shift_reg[23:20] + 3;
            if (shift_reg[27:24] >= 5) shift_reg[27:24] = shift_reg[27:24] + 3;
            if (shift_reg[31:28] >= 5) shift_reg[31:28] = shift_reg[31:28] + 3;

            shift_reg = shift_reg << 1;
        end

        d0 <= shift_reg[19:16]; // Units
        d1 <= shift_reg[23:20]; // Tens
        d2 <= shift_reg[27:24]; // Hundreds
        d3 <= shift_reg[31:28]; // Thousands
    end

    // Digit multiplexing
    always @(*) begin
        case (digit_sel)
            2'b00: begin an = 4'b1110; seg = seg_decode(d0); end
            2'b01: begin an = 4'b1101; seg = seg_decode(d1); end
            2'b10: begin an = 4'b1011; seg = seg_decode(d2); end
            2'b11: begin an = 4'b0111; seg = seg_decode(d3); end
            default: begin an = 4'b1111; seg = 7'b1111111; end
        endcase
    end

    // Seven segment decoder (active-low)
    function [6:0] seg_decode;
        input [3:0] val;
        begin
            case (val)
                4'd0: seg_decode = 7'b1000000;
                4'd1: seg_decode = 7'b1111001;
                4'd2: seg_decode = 7'b0100100;
                4'd3: seg_decode = 7'b0110000;
                4'd4: seg_decode = 7'b0011001;
                4'd5: seg_decode = 7'b0010010;
                4'd6: seg_decode = 7'b0000010;
                4'd7: seg_decode = 7'b1111000;
                4'd8: seg_decode = 7'b0000000;
                4'd9: seg_decode = 7'b0010000;
                default: seg_decode = 7'b1111111;
            endcase
        end
    endfunction

endmodule

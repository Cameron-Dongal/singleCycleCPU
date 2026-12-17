// Adapted from https://github.com/Avinashabroy/Seven_Segment_Display_FPGA_Project
// Licensed under the MIT License (see fpga/seven_seg/LICENSE).
// Modified for Nexys A7-100T: widened to 16-bit inputs and extended to 8 digits (AN[7:0]).
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Seven Segment Display Controller Example
//
//////////////////////////////////////////////////////////////////////////////////

module SSD_Display(
    input clk,                  // 100 MHz clock
    input [15:0] data_right,    // displayed on AN[3:0] (0000-9999)
    input [15:0] data_left,     // displayed on AN[7:4] (0000-9999)
    output reg [6:0] seg,       // 7 segments g-a (active low: {CG,CF,CE,CD,CC,CB,CA})
    output reg [7:0] an         // 8 anodes (digit enables, active low)
);

    reg [19:0] refresh = 0;     // refresh counter
    wire [2:0] digit_select;    // which digit is active (0..7)
    reg [3:0] digit_value;      // BCD value for current digit

    assign digit_select = refresh[19:17];

    always @(posedge clk) begin
        refresh <= refresh + 1;
    end

    wire [15:0] active_data = digit_select[2] ? data_left : data_right;

    // digit enable (active low for common-anode)
    always @(*) begin
        an = ~(8'b00000001 << digit_select);
        case(digit_select[1:0])
            2'd0: digit_value = active_data % 10;
            2'd1: digit_value = (active_data / 10) % 10;
            2'd2: digit_value = (active_data / 100) % 10;
            2'd3: digit_value = (active_data / 1000) % 10;
        endcase
    end

    // 7-seg decoder (active low for Basys3/Nexys)
    always @(*) begin
        case(digit_value)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;  // blank
        endcase
    end

endmodule

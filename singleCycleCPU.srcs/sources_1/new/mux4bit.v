`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/27/2026 08:38:43 PM
// Design Name: 
// Module Name: mux4bit
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module mux4bit(
    input [3:0] in1,
    input [3:0] in2,
    input sel,
    output [3:0] out
    );
    
    wire notsel = ~sel;
    wire [3:0] gated_a = in1 & {4{notsel}};
    wire [3:0] gated_b = in2 & {4{sel}};
    assign out = gated_a | gated_b;
    
endmodule

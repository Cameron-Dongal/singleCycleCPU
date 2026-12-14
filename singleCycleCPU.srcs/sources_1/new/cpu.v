`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 11:49:00 PM
// Design Name: 
// Module Name: cpu
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 16-bit single-cycle CPU based on MHRD / nand2tetris
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module cpu(
    input clk,
    input reset,
    input [15:0] instr,
    input [15:0] data,
    output [15:0] instrAddr,
    output [15:0] dataAddr,
    output [15:0] result,
    output write
    );
    
    wire [15:0] constant;
    wire ldM, ldA, ldD, op1, JifZ, cToM;
    wire [1:0] op2;
    wire [3:0] opcode;
    
    decoder dec(
        .instr(instr),
        .constant(constant),
        .ldM(ldM),
        .ldA(ldA),
        .ldD(ldD),
        .op1(op1),
        .op2(op2),
        .opcode(opcode),
        .JifZ(JifZ),
        .cToM(cToM)
    );
    
    wire [15:0] ar_out;
    wire [15:0] mr_out;
    
    // op1 selects ALU in1: 0 -> MR, 1 -> 0 (passes ALU in2 through on add)
    wire [15:0] alu_in1;
    mux16bit op1_mux(
        .in1(mr_out),
        .in2(16'h0000),
        .sel(op1),
        .out(alu_in1)
    );
    
    // op2 selects ALU in2: 00 -> constant, 01 -> RAM data, 10 -> AR, 11 -> MR
    wire [15:0] alu_in2;
    mux4w16bit op2_mux(
        .in1(constant),
        .in2(data),
        .in3(ar_out),
        .in4(mr_out),
        .sel(op2),
        .out(alu_in2)
    );
    
    wire [15:0] alu_out;
    wire alu_zero;
    wire alu_neg;
    alu16bit alu(
        .in1(alu_in1),
        .in2(alu_in2),
        .opcode(opcode),
        .out(alu_out),
        .zero(alu_zero),
        .neg(alu_neg)
    );
    
    wire [15:0] res_out;
    mux16bit ctom_mux(
        .in1(alu_out),
        .in2(constant),
        .sel(cToM),
        .out(res_out)
    );
    
    register16bit AR(
        .in(res_out),
        .load(ldA),
        .clk(clk),
        .out(ar_out)
    );
    
    register16bit MR(
        .in(res_out),
        .load(ldM),
        .clk(clk),
        .out(mr_out)
    );
    
    wire pc_load = JifZ & alu_zero;
    counter16bit PC(
        .in(mr_out),
        .load(pc_load),
        .reset(reset),
        .clk(clk),
        .out(instrAddr)
    );
    
    assign dataAddr = ar_out;
    assign result = res_out;
    assign write = ldD;
    
endmodule

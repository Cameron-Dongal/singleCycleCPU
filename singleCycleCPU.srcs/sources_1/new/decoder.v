`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 11:35:00 PM
// Design Name: 
// Module Name: decoder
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


module decoder(
    input [15:0] instr,
    output [15:0] constant,
    output ldM,
    output ldA,
    output ldD,
    output op1,
    output [1:0] op2,
    output [3:0] opcode,
    output JifZ,
    output cToM
    );
    
    assign cToM = instr[15];
    
    // Select 5-bit ALU immediate when cToM=0, or 15-bit constant when cToM=1
    mux16bit const_mux(
        .in1({11'b0, instr[4:0]}),
        .in2({1'b0, instr[14:0]}),
        .sel(cToM),
        .out(constant)
    );
    
    wire dst_none, dst_A, dst_M, dst_D;
    demux4w dst_demux(
        .in(1'b1),
        .sel(instr[14:13]),
        .out1(dst_none),
        .out2(dst_A),
        .out3(dst_M),
        .out4(dst_D)
    );
    
    mux ldM_mux(
        .in1(dst_M),
        .in2(1'b1),
        .sel(cToM),
        .out(ldM)
    );
    
    mux ldA_mux(
        .in1(dst_A),
        .in2(1'b0),
        .sel(cToM),
        .out(ldA)
    );
    
    mux ldD_mux(
        .in1(dst_D),
        .in2(1'b0),
        .sel(cToM),
        .out(ldD)
    );
    
    assign op1 = instr[12];
    assign op2 = instr[11:10];
    assign opcode = instr[9:6];
    
    mux jifz_mux(
        .in1(instr[5]),
        .in2(1'b0),
        .sel(cToM),
        .out(JifZ)
    );
    
endmodule

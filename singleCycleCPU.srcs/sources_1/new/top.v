`timescale 1ns / 1ps

module top #(
    parameter [31:0] depth_p = 256,
    parameter [0:0] rom_init_p = 0,
    parameter rom_file_p = "program.hex"
)(
    input clk,
    input reset,
    output [15:0] instrAddr,
    output [15:0] dataAddr,
    output [15:0] result,
    output write
    );
    
    localparam addr_width_lp = $clog2(depth_p);
    
    wire [15:0] instr;
    wire [15:0] data;
    
    cpu cpu_core(
        .clk(clk),
        .reset(reset),
        .instr(instr),
        .data(data),
        .instrAddr(instrAddr),
        .dataAddr(dataAddr),
        .result(result),
        .write(write)
    );
    
    // Instruction ROM (read-only)
    ram #(
        .width_p(16),
        .depth_p(depth_p),
        .init_p(rom_init_p),
        .filename_p(rom_file_p)
    ) instr_rom(
        .clk_i(clk),
        .reset_i(reset),
        .wr_valid_i(1'b0),
        .wr_data_i(16'h0000),
        .wr_addr_i({addr_width_lp{1'b0}}),
        .rd_addr_i(instrAddr[addr_width_lp-1:0]),
        .rd_data_o(instr)
    );
    
    // Data RAM (combinational read, synchronous write)
    ram #(
        .width_p(16),
        .depth_p(depth_p),
        .init_p(0)
    ) data_ram(
        .clk_i(clk),
        .reset_i(reset),
        .wr_valid_i(write),
        .wr_data_i(result),
        .wr_addr_i(dataAddr[addr_width_lp-1:0]),
        .rd_addr_i(dataAddr[addr_width_lp-1:0]),
        .rd_data_o(data)
    );
    
endmodule

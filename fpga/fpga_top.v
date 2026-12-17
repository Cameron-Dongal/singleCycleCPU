`timescale 1ns / 1ps

module fpga_top #(
    parameter div_bit = 22
)(
    input clk,
    input btnc,
    input [15:0] sw,
    output reg [15:0] led = 16'h0000,
    output ca, cb, cc, cd, ce, cf, cg,
    output dp,
    output [7:0] an
);

    reg [div_bit:0] clk_div = 0; // divides 100mhz down to 12hz so updates are readable
    always @(posedge clk) begin
        clk_div <= clk_div + 1;
    end

    wire cpu_clk = clk_div[div_bit];

    wire [15:0] instr;
    wire [15:0] ram_data;
    wire [15:0] instrAddr;
    wire [15:0] dataAddr;
    wire [15:0] result;
    wire write;

    // memory-mapped switch input at address 30 (0x001E)
    wire [15:0] cpu_data = (dataAddr == 16'h001E) ? sw : ram_data;

    cpu cpu_core (
        .clk(cpu_clk),
        .reset(btnc),
        .instr(instr),
        .data(cpu_data),
        .instrAddr(instrAddr),
        .dataAddr(dataAddr),
        .result(result),
        .write(write)
    );

    ram #(
        .width_p(16),
        .depth_p(256),
        .init_p(1),
        .filename_p("program.hex")
    ) instr_rom (
        .clk_i(cpu_clk),
        .reset_i(btnc),
        .wr_valid_i(1'b0),
        .wr_data_i(16'h0000),
        .wr_addr_i(8'h00),
        .rd_addr_i(instrAddr[7:0]),
        .rd_data_o(instr)
    );

    ram #(
        .width_p(16),
        .depth_p(256),
        .init_p(0)
    ) data_ram (
        .clk_i(cpu_clk),
        .reset_i(btnc),
        .wr_valid_i(write),
        .wr_data_i(result),
        .wr_addr_i(dataAddr[7:0]),
        .rd_addr_i(dataAddr[7:0]),
        .rd_data_o(ram_data)
    );

    // memory-mapped LED / display output at address 31 (0x001F)
    always @(posedge cpu_clk) begin
        if (btnc)
            led <= 16'h0000;
        else if (write && dataAddr == 16'h001F)
            led <= result;
    end

    // left 7-seg shows sw input, right 7-seg shows CPU result
    SSD_Display disp (
        .clk(clk),
        .data_right(led),
        .data_left(sw),
        .seg({cg, cf, ce, cd, cc, cb, ca}),
        .an(an)
    );
    assign dp = 1'b1;

endmodule

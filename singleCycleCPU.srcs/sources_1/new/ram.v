`timescale 1ns / 1ps

`ifndef HEXPATH
 `define HEXPATH ""
`endif

module ram #(
    parameter [31:0] width_p = 16,
    parameter [31:0] depth_p = 256,
    parameter [0:0] init_p = 0,
    parameter filename_p = "memory_init_file.hex"
)(
    input clk_i,
    input reset_i,
    input wr_valid_i,
    input [width_p-1:0] wr_data_i,
    input [$clog2(depth_p)-1:0] wr_addr_i,
    input [$clog2(depth_p)-1:0] rd_addr_i,
    output [width_p-1:0] rd_data_o
);

    reg [width_p-1:0] my_ram [0:depth_p-1];

    // Combinational read for single-cycle access
    assign rd_data_o = my_ram[rd_addr_i];

    // Synchronous write on clock edge
    always @(posedge clk_i) begin
        if (wr_valid_i && !reset_i) begin
            my_ram[wr_addr_i] <= wr_data_i;
        end
    end

    integer i;
    initial begin
        if (init_p) begin
            $readmemh({`HEXPATH, filename_p}, my_ram, 0, depth_p-1);
        end else begin
            for (i = 0; i < depth_p; i = i + 1) begin
                my_ram[i] = {width_p{1'b0}};
            end
        end
    end

endmodule

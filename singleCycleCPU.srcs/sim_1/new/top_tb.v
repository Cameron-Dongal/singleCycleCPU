`timescale 1ns / 1ps

module top_tb;
    reg clk;
    reg reset;
    wire [15:0] instrAddr;
    wire [15:0] dataAddr;
    wire [15:0] result;
    wire write;

    top #(
        .depth_p(256),
        .rom_init_p(0)
    ) dut (
        .clk(clk),
        .reset(reset),
        .instrAddr(instrAddr),
        .dataAddr(dataAddr),
        .result(result),
        .write(write)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    integer cycles;

    initial begin
        $dumpfile("top_tb.vcd");
        $dumpvars(0, top_tb);

        // Program: compute sum = 3 + 2 + 1 = 6
        // RAM[0] = counter n, RAM[1] = running sum
        // Instruction format (cToM=0): {1'b0, dst[1:0], op1, op2[1:0], opcode[3:0], JifZ, imm[4:0]}
        //   dst: 00=none, 01=AR, 10=MR, 11=RAM[AR]
        //   op1: 0=MR, 1=0
        //   op2: 00=const, 01=RAM[AR], 10=AR, 11=MR
        dut.instr_rom.my_ram[0]  = 16'b0_01_1_00_0000_0_00000; // AR <= 0
        dut.instr_rom.my_ram[1]  = 16'b1_000_0000_0000_0011;  // MR <= 3
        dut.instr_rom.my_ram[2]  = 16'b0_11_1_11_0000_0_00000; // RAM[0] <= MR (n = 3)
        dut.instr_rom.my_ram[3]  = 16'b0_01_1_00_0000_0_00001; // AR <= 1
        dut.instr_rom.my_ram[4]  = 16'b1_000_0000_0000_0000;  // MR <= 0
        dut.instr_rom.my_ram[5]  = 16'b0_11_1_11_0000_0_00000; // RAM[1] <= MR (sum = 0)

        // LOOP (PC = 6):
        dut.instr_rom.my_ram[6]  = 16'b0_01_1_00_0000_0_00000; // AR <= 0 (n)
        dut.instr_rom.my_ram[7]  = 16'b1_000_0000_0001_0011;  // MR <= 19 (DONE addr)
        dut.instr_rom.my_ram[8]  = 16'b0_00_1_01_0000_1_00000; // if (RAM[0] == 0) jump to MR (19)
        dut.instr_rom.my_ram[9]  = 16'b0_10_1_01_0000_0_00000; // MR <= RAM[0] (n)
        dut.instr_rom.my_ram[10] = 16'b0_01_1_00_0000_0_00001; // AR <= 1 (sum)
        dut.instr_rom.my_ram[11] = 16'b0_10_0_01_0000_0_00000; // MR <= MR + RAM[1] (n + sum)
        dut.instr_rom.my_ram[12] = 16'b0_11_1_11_0000_0_00000; // RAM[1] <= MR
        dut.instr_rom.my_ram[13] = 16'b0_01_1_00_0000_0_00000; // AR <= 0 (n)
        dut.instr_rom.my_ram[14] = 16'b0_10_1_01_0000_0_00000; // MR <= RAM[0]
        dut.instr_rom.my_ram[15] = 16'b0_10_0_00_0100_0_00001; // MR <= MR - 1
        dut.instr_rom.my_ram[16] = 16'b0_11_1_11_0000_0_00000; // RAM[0] <= MR (n - 1)
        dut.instr_rom.my_ram[17] = 16'b1_000_0000_0000_0110;  // MR <= 6 (LOOP addr)
        dut.instr_rom.my_ram[18] = 16'b0_00_0_11_0100_1_00000; // if (MR - MR == 0) jump to MR (6)

        // DONE (PC = 19):
        dut.instr_rom.my_ram[19] = 16'b0_01_1_00_0000_0_00001; // AR <= 1
        dut.instr_rom.my_ram[20] = 16'b0_10_1_01_0000_0_00000; // MR <= RAM[1] (6)

        // Reset PC to 0
        reset = 1'b1;
        @(posedge clk); #1;
        if (instrAddr !== 16'd0) $fatal(1, "FAIL reset: instrAddr=%d", instrAddr);
        reset = 1'b0;

        // Run until PC reaches 21 (with timeout guard)
        cycles = 0;
        while (instrAddr !== 16'd21 && cycles < 100) begin
            @(posedge clk); #1;
            cycles = cycles + 1;
        end

        if (instrAddr !== 16'd21)
            $fatal(1, "FAIL timeout: stuck at PC=%d after %0d cycles", instrAddr, cycles);
        if (dut.data_ram.my_ram[0] !== 16'd0)
            $fatal(1, "FAIL RAM[0]: expected 0, got %d", dut.data_ram.my_ram[0]);
        if (dut.data_ram.my_ram[1] !== 16'd6)
            $fatal(1, "FAIL RAM[1]: expected 6, got %d", dut.data_ram.my_ram[1]);
        if (dut.cpu_core.mr_out !== 16'd6)
            $fatal(1, "FAIL MR: expected 6, got %d", dut.cpu_core.mr_out);
        if (dataAddr !== 16'd1)
            $fatal(1, "FAIL AR: expected 1, got %d", dataAddr);

        $display("PASS: completed in %0d cycles | RAM[0]=%0d RAM[1]=%0d MR=%0d AR=%0d",
                 cycles, dut.data_ram.my_ram[0], dut.data_ram.my_ram[1],
                 dut.cpu_core.mr_out, dataAddr);
        $finish;
    end
endmodule

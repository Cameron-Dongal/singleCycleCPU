`timescale 1ns / 1ps

module alu_tb;
    reg [15:0] a;
    reg [15:0] b;
    reg [3:0] opcode;
    wire [15:0] out;
    wire zero;
    wire neg;

    integer fails = 0;
    integer tests = 0;


    alu16bit dut(
        .in1(a),
        .in2(b),
        .opcode(opcode),
        .out(out),
        .zero(zero),
        .neg(neg)
    );


        
    function [15:0] expected;
        input [15:0] in1, in2;
        input [3:0] op;
        begin
            case (op)
                4'h0: expected = in1 + in2;
                4'h1: expected = ~(in1 + in2);
                4'h2: expected = ~(in1 & in2);
                4'h3: expected = in1 & in2;
                4'h4: expected = in1 - in2;
                4'h5: expected = ~(in1 - in2);
                4'h6: expected = ~(in1 & ~in2);
                4'h7: expected = in1 & ~in2;
                4'h8: expected = in2 - in1 - 16'd1;
                4'h9: expected = in1 - in2;
                4'ha: expected = ~(~in1 & in2);
                4'hb: expected = ~in1 & in2;
                4'hc: expected = -(in1 + in2) - 16'd1;
                4'hd: expected = in1 + in2;
                4'he: expected = in1 | in2;
                4'hf: expected = ~(in1 | in2);
                default: expected = 16'h0000;
            endcase
        end
    endfunction

    task check;
        input [15:0] test_in1, test_in2;
        input [3:0] test_opcode;
        reg [15:0] exp;
        begin
            a = test_in1;
            b = test_in2;
            opcode = test_opcode;
            #10;
            tests = tests + 1;
            exp = expected(test_in1, test_in2, test_opcode);
            if (out !== exp) begin
                fails = fails + 1;
                $error("FAIL: op = %h in1 = %h, in2 = %h, got = %h, expected = %h", opcode, a, b, out, exp);
            end
        end
    endtask

    integer i, j;
    initial begin
        for (i = 0; i < 16; i = i + 1) begin
            check(16'h0000, 16'h0000, i[3:0]); // edges
            check(16'hFFFF, 16'hFFFF, i[3:0]);
            check(16'hFFFF, 16'h0000, i[3:0]);
            check(16'h0000, 16'hFFFF, i[3:0]);
            check(16'hFFFF, 16'h0001, i[3:0]);
            check(16'h0001, 16'hFFFF, i[3:0]);
            check(16'h1234, 16'hEDCC, i[3:0]); // this two should theorhetically
            check(16'h9A55, 16'h3455, i[3:0]); // cover every possible output
        end

        for (j = 0; j < 500; j = j + 1) begin     //tests random inputs for in1, in2, opcode
            check($random, $random, $random);
        end

    if (fails > 0)                                              //self checking
        $fatal(1, "tests failed: %0d fails detected", fails);
    else
        $display("don, tests = %0d, failures = %0d", tests, fails);
    $finish;
    end



endmodule

`timescale 1ns/1ps

// Exhaustive self-checking testbench for mult_array.
// Inputs are driven on the falling edge, so they are stable at every rising edge.
// Each vector is held for 2 cycles (the latency), then p is checked.
module tb_mult;

    reg        clk   = 1'b0;
    reg        rst_n = 1'b0;
    reg  [3:0] a     = 4'd0;
    reg  [3:0] b     = 4'd0;
    wire [7:0] p;

    reg  [7:0] expected;
    integer    i, j;
    integer    vectors = 0;
    integer    errors  = 0;

    mult_array dut (
        .clk  (clk),
        .rst_n(rst_n),
        .a    (a),
        .b    (b),
        .p    (p)
    );

    // 10 ns clock
    always #5 clk = ~clk;

    initial begin
        $dumpfile("mult.vcd");
        $dumpvars(0, tb_mult);
        $timeformat(-9, 0, " ns", 0);

        // hold reset low for the first 2 cycles
        repeat (2) @(negedge clk);
        rst_n = 1'b1;

        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                a = i;
                b = j;
                expected = i * j;

                // edge 1: a, b captured; edge 2: product captured into p
                repeat (2) @(posedge clk);
                @(negedge clk);

                vectors = vectors + 1;
                if (p !== expected) begin
                    errors = errors + 1;
                    $display("MISMATCH at %0t: a=%0d b=%0d p=%0d expected=%0d",
                             $time, a, b, p, expected);
                end
            end
        end

        if (errors == 0)
            $display("PASS: %0d vectors checked, %0d errors", vectors, errors);
        else
            $display("FAIL: %0d vectors checked, %0d errors", vectors, errors);

        $finish;
    end

endmodule

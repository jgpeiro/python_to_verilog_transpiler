`timescale 1ns/1ps
module tb_min_sum;
    parameter WIDTH=32; parameter FRAC_BITS=16;
    reg clk, reset_n, ap_start; wire ap_busy, ap_done;
    integer pass_count, fail_count;
    reg signed [WIDTH-1:0] a;
    reg signed [WIDTH-1:0] b;
    reg signed [WIDTH-1:0] c;
    reg signed [WIDTH-1:0] d;
    wire signed [WIDTH-1:0] res;

    // Real types for test stimulus
    real r_a;
    real r_b;
    real r_c;
    real r_d;
    min_sum_vl dut (.clk(clk), .reset_n(reset_n), .ap_start(ap_start), .ap_busy(ap_busy), .ap_done(ap_done),
        .a(a), .b(b), .c(c), .d(d),
        .res(res)
    );
    initial begin clk=0; forever #5 clk=~clk; end
    initial begin #100000 $display("ERROR: Safety Timeout Reached"); $finish; end
    initial begin
        $dumpfile("output/vcd/min_sum.vcd"); $dumpvars(0, tb_min_sum);
        reset_n=0; ap_start=0; #20; reset_n=1; #20;
        pass_count = 0; fail_count = 0;
        $display("\n==========================================================");
        $display("Running Testbench for min_sum (Fixed Point 32.16)");
        $display("==========================================================\n");
        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_a = 1;
        a = to_fixed(r_a);
        r_b = 2;
        b = to_fixed(r_b);
        r_c = 3;
        c = to_fixed(r_c);
        r_d = 4;
        d = to_fixed(r_d);
        $display("  Inputs:   a=%0.4f, b=%0.4f, c=%0.4f, d=%0.4f", to_real(a), to_real(b), to_real(c), to_real(d));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 9, to_real(res));
        if ((abs_real(to_real(res) - 9) < 0.1)) begin
            $display("  Result: [PASS]\n");
            pass_count = pass_count + 1;
        end else begin
            $display("  Result: [FAIL]\n");
            fail_count = fail_count + 1;
        end
        @(posedge clk);

        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_a = 5;
        a = to_fixed(r_a);
        r_b = 5;
        b = to_fixed(r_b);
        r_c = 5;
        c = to_fixed(r_c);
        r_d = 5;
        d = to_fixed(r_d);
        $display("  Inputs:   a=%0.4f, b=%0.4f, c=%0.4f, d=%0.4f", to_real(a), to_real(b), to_real(c), to_real(d));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 15, to_real(res));
        if ((abs_real(to_real(res) - 15) < 0.1)) begin
            $display("  Result: [PASS]\n");
            pass_count = pass_count + 1;
        end else begin
            $display("  Result: [FAIL]\n");
            fail_count = fail_count + 1;
        end
        @(posedge clk);

        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_a = 10;
        a = to_fixed(r_a);
        r_b = 1;
        b = to_fixed(r_b);
        r_c = 8;
        c = to_fixed(r_c);
        r_d = 3;
        d = to_fixed(r_d);
        $display("  Inputs:   a=%0.4f, b=%0.4f, c=%0.4f, d=%0.4f", to_real(a), to_real(b), to_real(c), to_real(d));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 21, to_real(res));
        if ((abs_real(to_real(res) - 21) < 0.1)) begin
            $display("  Result: [PASS]\n");
            pass_count = pass_count + 1;
        end else begin
            $display("  Result: [FAIL]\n");
            fail_count = fail_count + 1;
        end
        @(posedge clk);

        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_a = 0;
        a = to_fixed(r_a);
        r_b = 5;
        b = to_fixed(r_b);
        r_c = 10;
        c = to_fixed(r_c);
        r_d = 15;
        d = to_fixed(r_d);
        $display("  Inputs:   a=%0.4f, b=%0.4f, c=%0.4f, d=%0.4f", to_real(a), to_real(b), to_real(c), to_real(d));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 30, to_real(res));
        if ((abs_real(to_real(res) - 30) < 0.1)) begin
            $display("  Result: [PASS]\n");
            pass_count = pass_count + 1;
        end else begin
            $display("  Result: [FAIL]\n");
            fail_count = fail_count + 1;
        end
        @(posedge clk);

        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_a = 2;
        a = to_fixed(r_a);
        r_b = 3;
        b = to_fixed(r_b);
        r_c = 1;
        c = to_fixed(r_c);
        r_d = 4;
        d = to_fixed(r_d);
        $display("  Inputs:   a=%0.4f, b=%0.4f, c=%0.4f, d=%0.4f", to_real(a), to_real(b), to_real(c), to_real(d));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 9, to_real(res));
        if ((abs_real(to_real(res) - 9) < 0.1)) begin
            $display("  Result: [PASS]\n");
            pass_count = pass_count + 1;
        end else begin
            $display("  Result: [FAIL]\n");
            fail_count = fail_count + 1;
        end
        @(posedge clk);

        $display("\n==========================================================");
        $display("SUMMARY: %0d Passed, %0d Failed", pass_count, fail_count);
        if (fail_count == 0) $display("RESULT: [PASS]");
        else $display("RESULT: [FAIL]");
        $display("==========================================================\n");
        $finish;
    end

    // Helper Functions
    function integer to_fixed; input real val; begin
        to_fixed = val * (2.0**FRAC_BITS);
    end endfunction
    function real to_real; input integer val; begin
        to_real = $itor(val) / (2.0**FRAC_BITS);
    end endfunction
    function real to_real_signed; input integer val; begin
        to_real_signed = $itor($signed(val)) / (2.0**FRAC_BITS);
    end endfunction
    function real abs_real; input real val; begin
        abs_real = (val < 0) ? -val : val;
    end endfunction
endmodule
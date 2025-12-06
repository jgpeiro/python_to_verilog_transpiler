`timescale 1ns/1ps
module tb_weighted_avg;
    parameter WIDTH=32; parameter FRAC_BITS=16;
    reg clk, reset_n, ap_start; wire ap_busy, ap_done;
    integer pass_count, fail_count;
    reg signed [WIDTH-1:0] v1;
    reg signed [WIDTH-1:0] w1;
    reg signed [WIDTH-1:0] v2;
    reg signed [WIDTH-1:0] w2;
    wire signed [WIDTH-1:0] res;

    // Real types for test stimulus
    real r_v1;
    real r_w1;
    real r_v2;
    real r_w2;
    weighted_avg_vl dut (.clk(clk), .reset_n(reset_n), .ap_start(ap_start), .ap_busy(ap_busy), .ap_done(ap_done),
        .v1(v1), .w1(w1), .v2(v2), .w2(w2),
        .res(res)
    );
    initial begin clk=0; forever #5 clk=~clk; end
    initial begin #100000 $display("ERROR: Safety Timeout Reached"); $finish; end
    initial begin
        $dumpfile("output/vcd/weighted_avg.vcd"); $dumpvars(0, tb_weighted_avg);
        reset_n=0; ap_start=0; #20; reset_n=1; #20;
        pass_count = 0; fail_count = 0;
        $display("\n==========================================================");
        $display("Running Testbench for weighted_avg (Fixed Point 32.16)");
        $display("==========================================================\n");
        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_v1 = 10;
        v1 = to_fixed(r_v1);
        r_w1 = 1;
        w1 = to_fixed(r_w1);
        r_v2 = 20;
        v2 = to_fixed(r_v2);
        r_w2 = 1;
        w2 = to_fixed(r_w2);
        $display("  Inputs:   v1=%0.4f, w1=%0.4f, v2=%0.4f, w2=%0.4f", to_real(v1), to_real(w1), to_real(v2), to_real(w2));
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
        r_v1 = 10;
        v1 = to_fixed(r_v1);
        r_w1 = 3;
        w1 = to_fixed(r_w1);
        r_v2 = 20;
        v2 = to_fixed(r_v2);
        r_w2 = 1;
        w2 = to_fixed(r_w2);
        $display("  Inputs:   v1=%0.4f, w1=%0.4f, v2=%0.4f, w2=%0.4f", to_real(v1), to_real(w1), to_real(v2), to_real(w2));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 12.5, to_real(res));
        if ((abs_real(to_real(res) - 12.5) < 0.1)) begin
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
        r_v1 = 100;
        v1 = to_fixed(r_v1);
        r_w1 = 2;
        w1 = to_fixed(r_w1);
        r_v2 = 50;
        v2 = to_fixed(r_v2);
        r_w2 = 2;
        w2 = to_fixed(r_w2);
        $display("  Inputs:   v1=%0.4f, w1=%0.4f, v2=%0.4f, w2=%0.4f", to_real(v1), to_real(w1), to_real(v2), to_real(w2));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 75, to_real(res));
        if ((abs_real(to_real(res) - 75) < 0.1)) begin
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
        r_v1 = 5;
        v1 = to_fixed(r_v1);
        r_w1 = 5;
        w1 = to_fixed(r_w1);
        r_v2 = 15;
        v2 = to_fixed(r_v2);
        r_w2 = 5;
        w2 = to_fixed(r_w2);
        $display("  Inputs:   v1=%0.4f, w1=%0.4f, v2=%0.4f, w2=%0.4f", to_real(v1), to_real(w1), to_real(v2), to_real(w2));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 10, to_real(res));
        if ((abs_real(to_real(res) - 10) < 0.1)) begin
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
        r_v1 = 0;
        v1 = to_fixed(r_v1);
        r_w1 = 1;
        w1 = to_fixed(r_w1);
        r_v2 = 10;
        v2 = to_fixed(r_v2);
        r_w2 = 1;
        w2 = to_fixed(r_w2);
        $display("  Inputs:   v1=%0.4f, w1=%0.4f, v2=%0.4f, w2=%0.4f", to_real(v1), to_real(w1), to_real(v2), to_real(w2));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 5, to_real(res));
        if ((abs_real(to_real(res) - 5) < 0.1)) begin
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
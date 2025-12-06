`timescale 1ns/1ps
module tb_iir_filter;
    parameter WIDTH=32; parameter FRAC_BITS=16;
    reg clk, reset_n, ap_start; wire ap_busy, ap_done;
    integer pass_count, fail_count;
    reg signed [WIDTH-1:0] x;
    reg signed [WIDTH-1:0] y_prev;
    reg signed [WIDTH-1:0] alpha;
    wire signed [WIDTH-1:0] res;

    // Real types for test stimulus
    real r_x;
    real r_y_prev;
    real r_alpha;
    iir_filter_vl dut (.clk(clk), .reset_n(reset_n), .ap_start(ap_start), .ap_busy(ap_busy), .ap_done(ap_done),
        .x(x), .y_prev(y_prev), .alpha(alpha),
        .res(res)
    );
    initial begin clk=0; forever #5 clk=~clk; end
    initial begin #100000 $display("ERROR: Safety Timeout Reached"); $finish; end
    initial begin
        $dumpfile("output/vcd/iir_filter.vcd"); $dumpvars(0, tb_iir_filter);
        reset_n=0; ap_start=0; #20; reset_n=1; #20;
        pass_count = 0; fail_count = 0;
        $display("\n==========================================================");
        $display("Running Testbench for iir_filter (Fixed Point 32.16)");
        $display("==========================================================\n");
        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_x = 10;
        x = to_fixed(r_x);
        r_y_prev = 0;
        y_prev = to_fixed(r_y_prev);
        r_alpha = 0.5;
        alpha = to_fixed(r_alpha);
        $display("  Inputs:   x=%0.4f, y_prev=%0.4f, alpha=%0.4f", to_real(x), to_real(y_prev), to_real(alpha));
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

        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_x = 8;
        x = to_fixed(r_x);
        r_y_prev = 4;
        y_prev = to_fixed(r_y_prev);
        r_alpha = 0.25;
        alpha = to_fixed(r_alpha);
        $display("  Inputs:   x=%0.4f, y_prev=%0.4f, alpha=%0.4f", to_real(x), to_real(y_prev), to_real(alpha));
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

        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_x = 100;
        x = to_fixed(r_x);
        r_y_prev = 50;
        y_prev = to_fixed(r_y_prev);
        r_alpha = 0.1;
        alpha = to_fixed(r_alpha);
        $display("  Inputs:   x=%0.4f, y_prev=%0.4f, alpha=%0.4f", to_real(x), to_real(y_prev), to_real(alpha));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 55, to_real(res));
        if ((abs_real(to_real(res) - 55) < 0.1)) begin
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
        r_x = 20;
        x = to_fixed(r_x);
        r_y_prev = 10;
        y_prev = to_fixed(r_y_prev);
        r_alpha = 0.75;
        alpha = to_fixed(r_alpha);
        $display("  Inputs:   x=%0.4f, y_prev=%0.4f, alpha=%0.4f", to_real(x), to_real(y_prev), to_real(alpha));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 17.5, to_real(res));
        if ((abs_real(to_real(res) - 17.5) < 0.1)) begin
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
        r_x = 0;
        x = to_fixed(r_x);
        r_y_prev = 10;
        y_prev = to_fixed(r_y_prev);
        r_alpha = 0.5;
        alpha = to_fixed(r_alpha);
        $display("  Inputs:   x=%0.4f, y_prev=%0.4f, alpha=%0.4f", to_real(x), to_real(y_prev), to_real(alpha));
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
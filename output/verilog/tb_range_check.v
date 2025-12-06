`timescale 1ns/1ps
module tb_range_check;
    parameter WIDTH=32; parameter FRAC_BITS=16;
    reg clk, reset_n, ap_start; wire ap_busy, ap_done;
    integer pass_count, fail_count;
    reg signed [WIDTH-1:0] val;
    reg signed [WIDTH-1:0] low;
    reg signed [WIDTH-1:0] high;
    wire signed [WIDTH-1:0] res;

    // Real types for test stimulus
    real r_val;
    real r_low;
    real r_high;
    range_check_vl dut (.clk(clk), .reset_n(reset_n), .ap_start(ap_start), .ap_busy(ap_busy), .ap_done(ap_done),
        .val(val), .low(low), .high(high),
        .res(res)
    );
    initial begin clk=0; forever #5 clk=~clk; end
    initial begin #100000 $display("ERROR: Safety Timeout Reached"); $finish; end
    initial begin
        $dumpfile("output/vcd/range_check.vcd"); $dumpvars(0, tb_range_check);
        reset_n=0; ap_start=0; #20; reset_n=1; #20;
        pass_count = 0; fail_count = 0;
        $display("\n==========================================================");
        $display("Running Testbench for range_check (Fixed Point 32.16)");
        $display("==========================================================\n");
        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_val = 5;
        val = to_fixed(r_val);
        r_low = 0;
        low = to_fixed(r_low);
        r_high = 10;
        high = to_fixed(r_high);
        $display("  Inputs:   val=%0.4f, low=%0.4f, high=%0.4f", to_real(val), to_real(low), to_real(high));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 1, to_real(res));
        if ((abs_real(to_real(res) - 1) < 0.1)) begin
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
        r_val = -1;
        val = to_fixed(r_val);
        r_low = 0;
        low = to_fixed(r_low);
        r_high = 10;
        high = to_fixed(r_high);
        $display("  Inputs:   val=%0.4f, low=%0.4f, high=%0.4f", to_real(val), to_real(low), to_real(high));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 0, to_real(res));
        if ((abs_real(to_real(res) - 0) < 0.1)) begin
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
        r_val = 11;
        val = to_fixed(r_val);
        r_low = 0;
        low = to_fixed(r_low);
        r_high = 10;
        high = to_fixed(r_high);
        $display("  Inputs:   val=%0.4f, low=%0.4f, high=%0.4f", to_real(val), to_real(low), to_real(high));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 0, to_real(res));
        if ((abs_real(to_real(res) - 0) < 0.1)) begin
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
        r_val = 0;
        val = to_fixed(r_val);
        r_low = 0;
        low = to_fixed(r_low);
        r_high = 10;
        high = to_fixed(r_high);
        $display("  Inputs:   val=%0.4f, low=%0.4f, high=%0.4f", to_real(val), to_real(low), to_real(high));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 1, to_real(res));
        if ((abs_real(to_real(res) - 1) < 0.1)) begin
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
        r_val = 10;
        val = to_fixed(r_val);
        r_low = 0;
        low = to_fixed(r_low);
        r_high = 10;
        high = to_fixed(r_high);
        $display("  Inputs:   val=%0.4f, low=%0.4f, high=%0.4f", to_real(val), to_real(low), to_real(high));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 1, to_real(res));
        if ((abs_real(to_real(res) - 1) < 0.1)) begin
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
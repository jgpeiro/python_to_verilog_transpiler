`timescale 1ns/1ps
module tb_dist_sq;
    parameter WIDTH=32; parameter FRAC_BITS=16;
    reg clk, reset_n, ap_start; wire ap_busy, ap_done;
    integer pass_count, fail_count;
    reg signed [WIDTH-1:0] x1;
    reg signed [WIDTH-1:0] y1;
    reg signed [WIDTH-1:0] x2;
    reg signed [WIDTH-1:0] y2;
    wire signed [WIDTH-1:0] res;

    // Real types for test stimulus
    real r_x1;
    real r_y1;
    real r_x2;
    real r_y2;
    dist_sq_vl dut (.clk(clk), .reset_n(reset_n), .ap_start(ap_start), .ap_busy(ap_busy), .ap_done(ap_done),
        .x1(x1), .y1(y1), .x2(x2), .y2(y2),
        .res(res)
    );
    initial begin clk=0; forever #5 clk=~clk; end
    initial begin #100000 $display("ERROR: Safety Timeout Reached"); $finish; end
    initial begin
        $dumpfile("output/vcd/dist_sq.vcd"); $dumpvars(0, tb_dist_sq);
        reset_n=0; ap_start=0; #20; reset_n=1; #20;
        pass_count = 0; fail_count = 0;
        $display("\n==========================================================");
        $display("Running Testbench for dist_sq (Fixed Point 32.16)");
        $display("==========================================================\n");
        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_x1 = 0;
        x1 = to_fixed(r_x1);
        r_y1 = 0;
        y1 = to_fixed(r_y1);
        r_x2 = 3;
        x2 = to_fixed(r_x2);
        r_y2 = 4;
        y2 = to_fixed(r_y2);
        $display("  Inputs:   x1=%0.4f, y1=%0.4f, x2=%0.4f, y2=%0.4f", to_real(x1), to_real(y1), to_real(x2), to_real(y2));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 25, to_real(res));
        if ((abs_real(to_real(res) - 25) < 0.1)) begin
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
        r_x1 = 1;
        x1 = to_fixed(r_x1);
        r_y1 = 1;
        y1 = to_fixed(r_y1);
        r_x2 = 4;
        x2 = to_fixed(r_x2);
        r_y2 = 5;
        y2 = to_fixed(r_y2);
        $display("  Inputs:   x1=%0.4f, y1=%0.4f, x2=%0.4f, y2=%0.4f", to_real(x1), to_real(y1), to_real(x2), to_real(y2));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 25, to_real(res));
        if ((abs_real(to_real(res) - 25) < 0.1)) begin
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
        r_x1 = 0;
        x1 = to_fixed(r_x1);
        r_y1 = 0;
        y1 = to_fixed(r_y1);
        r_x2 = 0;
        x2 = to_fixed(r_x2);
        r_y2 = 0;
        y2 = to_fixed(r_y2);
        $display("  Inputs:   x1=%0.4f, y1=%0.4f, x2=%0.4f, y2=%0.4f", to_real(x1), to_real(y1), to_real(x2), to_real(y2));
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
        r_x1 = 2;
        x1 = to_fixed(r_x1);
        r_y1 = 3;
        y1 = to_fixed(r_y1);
        r_x2 = 5;
        x2 = to_fixed(r_x2);
        r_y2 = 7;
        y2 = to_fixed(r_y2);
        $display("  Inputs:   x1=%0.4f, y1=%0.4f, x2=%0.4f, y2=%0.4f", to_real(x1), to_real(y1), to_real(x2), to_real(y2));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 25, to_real(res));
        if ((abs_real(to_real(res) - 25) < 0.1)) begin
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
        r_x1 = 10;
        x1 = to_fixed(r_x1);
        r_y1 = 10;
        y1 = to_fixed(r_y1);
        r_x2 = 13;
        x2 = to_fixed(r_x2);
        r_y2 = 14;
        y2 = to_fixed(r_y2);
        $display("  Inputs:   x1=%0.4f, y1=%0.4f, x2=%0.4f, y2=%0.4f", to_real(x1), to_real(y1), to_real(x2), to_real(y2));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 25, to_real(res));
        if ((abs_real(to_real(res) - 25) < 0.1)) begin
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
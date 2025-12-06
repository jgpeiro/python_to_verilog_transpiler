`timescale 1ns/1ps
module tb_pipeline;
    parameter WIDTH=32; parameter FRAC_BITS=16;
    reg clk, reset_n, ap_start; wire ap_busy, ap_done;
    integer pass_count, fail_count;
    reg signed [WIDTH-1:0] x;
    reg signed [WIDTH-1:0] scale;
    reg signed [WIDTH-1:0] offset;
    reg signed [WIDTH-1:0] limit;
    wire signed [WIDTH-1:0] res;

    // Real types for test stimulus
    real r_x;
    real r_scale;
    real r_offset;
    real r_limit;
    pipeline_vl dut (.clk(clk), .reset_n(reset_n), .ap_start(ap_start), .ap_busy(ap_busy), .ap_done(ap_done),
        .x(x), .scale(scale), .offset(offset), .limit(limit),
        .res(res)
    );
    initial begin clk=0; forever #5 clk=~clk; end
    initial begin #100000 $display("ERROR: Safety Timeout Reached"); $finish; end
    initial begin
        $dumpfile("output/vcd/pipeline.vcd"); $dumpvars(0, tb_pipeline);
        reset_n=0; ap_start=0; #20; reset_n=1; #20;
        pass_count = 0; fail_count = 0;
        $display("\n==========================================================");
        $display("Running Testbench for pipeline (Fixed Point 32.16)");
        $display("==========================================================\n");
        // Test: Test Case
        $display("Test Case: Test Case");
        @(posedge clk);
        r_x = 4;
        x = to_fixed(r_x);
        r_scale = 2;
        scale = to_fixed(r_scale);
        r_offset = 8;
        offset = to_fixed(r_offset);
        r_limit = 10;
        limit = to_fixed(r_limit);
        $display("  Inputs:   x=%0.4f, scale=%0.4f, offset=%0.4f, limit=%0.4f", to_real(x), to_real(scale), to_real(offset), to_real(limit));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 4, to_real(res));
        if ((abs_real(to_real(res) - 4) < 0.1)) begin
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
        r_x = 10;
        x = to_fixed(r_x);
        r_scale = 3;
        scale = to_fixed(r_scale);
        r_offset = 10;
        offset = to_fixed(r_offset);
        r_limit = 20;
        limit = to_fixed(r_limit);
        $display("  Inputs:   x=%0.4f, scale=%0.4f, offset=%0.4f, limit=%0.4f", to_real(x), to_real(scale), to_real(offset), to_real(limit));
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
        r_x = 8;
        x = to_fixed(r_x);
        r_scale = 4;
        scale = to_fixed(r_scale);
        r_offset = 0;
        offset = to_fixed(r_offset);
        r_limit = 100;
        limit = to_fixed(r_limit);
        $display("  Inputs:   x=%0.4f, scale=%0.4f, offset=%0.4f, limit=%0.4f", to_real(x), to_real(scale), to_real(offset), to_real(limit));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 8, to_real(res));
        if ((abs_real(to_real(res) - 8) < 0.1)) begin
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
        r_x = 16;
        x = to_fixed(r_x);
        r_scale = 1;
        scale = to_fixed(r_scale);
        r_offset = 0;
        offset = to_fixed(r_offset);
        r_limit = 5;
        limit = to_fixed(r_limit);
        $display("  Inputs:   x=%0.4f, scale=%0.4f, offset=%0.4f, limit=%0.4f", to_real(x), to_real(scale), to_real(offset), to_real(limit));
        ap_start = 1;
        @(posedge clk); ap_start = 0;
        wait(ap_done);
        #5;
        $display("  Output 0: Exp=%0.4f, Got=%0.4f", 4, to_real(res));
        if ((abs_real(to_real(res) - 4) < 0.1)) begin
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
        r_x = 5;
        x = to_fixed(r_x);
        r_scale = 5;
        scale = to_fixed(r_scale);
        r_offset = 15;
        offset = to_fixed(r_offset);
        r_limit = 15;
        limit = to_fixed(r_limit);
        $display("  Inputs:   x=%0.4f, scale=%0.4f, offset=%0.4f, limit=%0.4f", to_real(x), to_real(scale), to_real(offset), to_real(limit));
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
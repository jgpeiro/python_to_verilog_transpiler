`default_nettype none
module quad_disc_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] a,
    input wire signed [WIDTH-1:0] b,
    input wire signed [WIDTH-1:0] c,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] r_a;
    reg signed [WIDTH-1:0] t_2;
    reg signed [WIDTH-1:0] t_3;
    reg signed [WIDTH-1:0] t_1;
    reg signed [WIDTH-1:0] t_0;
    reg signed [WIDTH-1:0] r_b;
    reg signed [WIDTH-1:0] r_c;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, WAIT_OP_4, NEXT_5, STEP_6, WAIT_OP_7, NEXT_8, STEP_9, WAIT_OP_10, NEXT_11, STEP_12, WAIT_OP_13, NEXT_14, STEP_15, DONE
    } state_t;
    state_t state;

    // Sub-module Signals
    reg math_unit_0_start; wire math_unit_0_done;
    wire signed [WIDTH-1:0] math_unit_0_res;
    reg math_unit_1_start; wire math_unit_1_done;
    wire signed [WIDTH-1:0] math_unit_1_res;
    reg math_unit_2_start; wire math_unit_2_done;
    wire signed [WIDTH-1:0] math_unit_2_res;
    reg math_unit_3_start; wire math_unit_3_done;
    wire signed [WIDTH-1:0] math_unit_3_res;

    // Module Instances
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_0 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_0_start), .multiplicand(r_b), .multiplier(r_b), .product(math_unit_0_res), .valid_out(math_unit_0_done), .overflow()
    );
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_1 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_1_start), .multiplicand(262144), .multiplier(r_a), .product(math_unit_1_res), .valid_out(math_unit_1_done), .overflow()
    );
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_2 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_2_start), .multiplicand(t_3), .multiplier(r_c), .product(math_unit_2_res), .valid_out(math_unit_2_done), .overflow()
    );
    fixed_point_sqrt #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_3 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_3_start), .radicand((t_1 - t_2)), .root(math_unit_3_res), .valid_out(math_unit_3_done), .overflow(), .invalid()
    );

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            math_unit_0_start <= 0;
            math_unit_1_start <= 0;
            math_unit_2_start <= 0;
            math_unit_3_start <= 0;
            r_a <= 0;
            t_2 <= 0;
            t_3 <= 0;
            t_1 <= 0;
            t_0 <= 0;
            r_b <= 0;
            r_c <= 0;
            res <= 0;
        end else begin
            case (state)
                IDLE: begin
                    ap_busy <= 0;
                    ap_done <= 0;
                    if (ap_start) begin ap_busy <= 1; state <= CAPTURE_2; end
                end
                CAPTURE_2: begin
                    r_a <= a;
                    r_b <= b;
                    r_c <= c;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    math_unit_0_start <= 1;
                    state <= WAIT_OP_4;
                end
                WAIT_OP_4: begin
                    math_unit_0_start <= 0;
                    if (math_unit_0_done) begin
                        t_1 <= math_unit_0_res;
                        state <= NEXT_5;
                    end
                end
                NEXT_5: begin
                    state <= STEP_6;
                end
                STEP_6: begin
                    math_unit_1_start <= 1;
                    state <= WAIT_OP_7;
                end
                WAIT_OP_7: begin
                    math_unit_1_start <= 0;
                    if (math_unit_1_done) begin
                        t_3 <= math_unit_1_res;
                        state <= NEXT_8;
                    end
                end
                NEXT_8: begin
                    state <= STEP_9;
                end
                STEP_9: begin
                    math_unit_2_start <= 1;
                    state <= WAIT_OP_10;
                end
                WAIT_OP_10: begin
                    math_unit_2_start <= 0;
                    if (math_unit_2_done) begin
                        t_2 <= math_unit_2_res;
                        state <= NEXT_11;
                    end
                end
                NEXT_11: begin
                    state <= STEP_12;
                end
                STEP_12: begin
                    math_unit_3_start <= 1;
                    state <= WAIT_OP_13;
                end
                WAIT_OP_13: begin
                    math_unit_3_start <= 0;
                    if (math_unit_3_done) begin
                        t_0 <= math_unit_3_res;
                        state <= NEXT_14;
                    end
                end
                NEXT_14: begin
                    state <= STEP_15;
                end
                STEP_15: begin
                    res <= t_0;
                    state <= DONE;
                    state <= DONE;
                end
                DONE: begin
                    ap_done <= 1; ap_busy <= 0; state <= IDLE;
                end
            endcase
        end
    end
endmodule
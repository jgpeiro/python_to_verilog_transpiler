`default_nettype none
module weighted_avg_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] v1,
    input wire signed [WIDTH-1:0] w1,
    input wire signed [WIDTH-1:0] v2,
    input wire signed [WIDTH-1:0] w2,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] r_v1;
    reg signed [WIDTH-1:0] t_2;
    reg signed [WIDTH-1:0] r_v2;
    reg signed [WIDTH-1:0] r_w1;
    reg signed [WIDTH-1:0] t_1;
    reg signed [WIDTH-1:0] t_0;
    reg signed [WIDTH-1:0] r_w2;
    reg signed [WIDTH-1:0] total_weight;
    reg signed [WIDTH-1:0] weighted_sum;

    // State Machine
    typedef enum logic [5-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, STEP_4, IF_TRUE_5, IF_JOIN_6, WAIT_OP_7, NEXT_8, STEP_9, WAIT_OP_10, NEXT_11, STEP_12, STEP_13, WAIT_OP_14, NEXT_15, STEP_16, DONE
    } state_t;
    state_t state;

    // Sub-module Signals
    reg math_unit_0_start; wire math_unit_0_done;
    wire signed [WIDTH-1:0] math_unit_0_res;
    reg math_unit_1_start; wire math_unit_1_done;
    wire signed [WIDTH-1:0] math_unit_1_res;
    reg math_unit_2_start; wire math_unit_2_done;
    wire signed [WIDTH-1:0] math_unit_2_res;

    // Module Instances
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_0 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_0_start), .multiplicand(r_v1), .multiplier(r_w1), .product(math_unit_0_res), .valid_out(math_unit_0_done), .overflow()
    );
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_1 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_1_start), .multiplicand(r_v2), .multiplier(r_w2), .product(math_unit_1_res), .valid_out(math_unit_1_done), .overflow()
    );
    fixed_point_divider #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_2 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_2_start), .dividend(weighted_sum), .divisor(total_weight), .quotient(math_unit_2_res), .valid_out(math_unit_2_done), .overflow(), .div_by_zero()
    );

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            math_unit_0_start <= 0;
            math_unit_1_start <= 0;
            math_unit_2_start <= 0;
            r_v1 <= 0;
            t_2 <= 0;
            r_v2 <= 0;
            r_w1 <= 0;
            t_1 <= 0;
            t_0 <= 0;
            r_w2 <= 0;
            total_weight <= 0;
            weighted_sum <= 0;
            res <= 0;
        end else begin
            case (state)
                IDLE: begin
                    ap_busy <= 0;
                    ap_done <= 0;
                    if (ap_start) begin ap_busy <= 1; state <= CAPTURE_2; end
                end
                CAPTURE_2: begin
                    r_v1 <= v1;
                    r_w1 <= w1;
                    r_v2 <= v2;
                    r_w2 <= w2;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    total_weight <= (r_w1 + r_w2);
                    state <= STEP_4;
                end
                STEP_4: begin
                    if ((total_weight == 0)) state <= IF_TRUE_5;
                    else state <= IF_JOIN_6;
                end
                IF_TRUE_5: begin
                    res <= 0;
                    state <= DONE;
                end
                IF_JOIN_6: begin
                    math_unit_0_start <= 1;
                    state <= WAIT_OP_7;
                end
                WAIT_OP_7: begin
                    math_unit_0_start <= 0;
                    if (math_unit_0_done) begin
                        t_0 <= math_unit_0_res;
                        state <= NEXT_8;
                    end
                end
                NEXT_8: begin
                    state <= STEP_9;
                end
                STEP_9: begin
                    math_unit_1_start <= 1;
                    state <= WAIT_OP_10;
                end
                WAIT_OP_10: begin
                    math_unit_1_start <= 0;
                    if (math_unit_1_done) begin
                        t_1 <= math_unit_1_res;
                        state <= NEXT_11;
                    end
                end
                NEXT_11: begin
                    state <= STEP_12;
                end
                STEP_12: begin
                    weighted_sum <= (t_0 + t_1);
                    state <= STEP_13;
                end
                STEP_13: begin
                    math_unit_2_start <= 1;
                    state <= WAIT_OP_14;
                end
                WAIT_OP_14: begin
                    math_unit_2_start <= 0;
                    if (math_unit_2_done) begin
                        t_2 <= math_unit_2_res;
                        state <= NEXT_15;
                    end
                end
                NEXT_15: begin
                    state <= STEP_16;
                end
                STEP_16: begin
                    res <= t_2;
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
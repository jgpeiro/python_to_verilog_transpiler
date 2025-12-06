`default_nettype none
module min_sum_vl #(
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
    input wire signed [WIDTH-1:0] d,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] r_a;
    reg signed [WIDTH-1:0] min_val;
    reg signed [WIDTH-1:0] r_d;
    reg signed [WIDTH-1:0] r_b;
    reg signed [WIDTH-1:0] total;
    reg signed [WIDTH-1:0] r_c;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, STEP_4, IF_TRUE_5, IF_JOIN_6, STEP_7, IF_TRUE_8, IF_JOIN_9, STEP_10, IF_TRUE_11, IF_JOIN_12, STEP_13, STEP_14, DONE
    } state_t;
    state_t state;

    // Sub-module Signals

    // Module Instances

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            r_a <= 0;
            min_val <= 0;
            r_d <= 0;
            r_b <= 0;
            total <= 0;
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
                    r_d <= d;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    min_val <= r_a;
                    state <= STEP_4;
                end
                STEP_4: begin
                    if ((r_b < min_val)) state <= IF_TRUE_5;
                    else state <= IF_JOIN_6;
                end
                IF_TRUE_5: begin
                    min_val <= r_b;
                    state <= STEP_7;
                end
                IF_JOIN_6: begin
                    if ((r_c < min_val)) state <= IF_TRUE_8;
                    else state <= IF_JOIN_9;
                end
                STEP_7: begin
                    state <= IF_JOIN_6;
                end
                IF_TRUE_8: begin
                    min_val <= r_c;
                    state <= STEP_10;
                end
                IF_JOIN_9: begin
                    if ((r_d < min_val)) state <= IF_TRUE_11;
                    else state <= IF_JOIN_12;
                end
                STEP_10: begin
                    state <= IF_JOIN_9;
                end
                IF_TRUE_11: begin
                    min_val <= r_d;
                    state <= STEP_13;
                end
                IF_JOIN_12: begin
                    total <= (((r_a + r_b) + r_c) + r_d);
                    state <= STEP_14;
                end
                STEP_13: begin
                    state <= IF_JOIN_12;
                end
                STEP_14: begin
                    res <= (total - min_val);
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
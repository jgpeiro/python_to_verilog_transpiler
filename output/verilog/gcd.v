`default_nettype none
module gcd_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] a,
    input wire signed [WIDTH-1:0] b,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] r_a;
    reg signed [WIDTH-1:0] r_b;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, WHILE_HEAD_4, WHILE_BODY_5, WHILE_EXIT_6, IF_TRUE_7, IF_FALSE_8, IF_JOIN_9, STEP_10, STEP_11, DONE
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
            r_b <= 0;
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
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    state <= WHILE_HEAD_4;
                end
                WHILE_HEAD_4: begin
                    if ((r_b != 0)) state <= WHILE_BODY_5;
                    else state <= WHILE_EXIT_6;
                end
                WHILE_BODY_5: begin
                    if ((r_a > r_b)) state <= IF_TRUE_7;
                    else state <= IF_FALSE_8;
                end
                WHILE_EXIT_6: begin
                    res <= r_a;
                    state <= DONE;
                    state <= DONE;
                end
                IF_TRUE_7: begin
                    r_a <= (r_a - r_b);
                    state <= STEP_10;
                end
                IF_FALSE_8: begin
                    r_b <= (r_b - r_a);
                    state <= STEP_11;
                end
                IF_JOIN_9: begin
                    state <= WHILE_HEAD_4;
                end
                STEP_10: begin
                    state <= IF_JOIN_9;
                end
                STEP_11: begin
                    state <= IF_JOIN_9;
                end
                DONE: begin
                    ap_done <= 1; ap_busy <= 0; state <= IDLE;
                end
            endcase
        end
    end
endmodule
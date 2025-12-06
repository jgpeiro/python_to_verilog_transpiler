`default_nettype none
module fib_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] n,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] i;
    reg signed [WIDTH-1:0] a;
    reg signed [WIDTH-1:0] r_n;
    reg signed [WIDTH-1:0] temp;
    reg signed [WIDTH-1:0] b;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, IF_TRUE_4, IF_JOIN_5, STEP_6, STEP_7, STEP_8, WHILE_HEAD_9, WHILE_BODY_10, WHILE_EXIT_11, STEP_12, STEP_13, STEP_14, STEP_15, DONE
    } state_t;
    state_t state;

    // Sub-module Signals

    // Module Instances

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            i <= 0;
            a <= 0;
            r_n <= 0;
            temp <= 0;
            b <= 0;
            res <= 0;
        end else begin
            case (state)
                IDLE: begin
                    ap_busy <= 0;
                    ap_done <= 0;
                    if (ap_start) begin ap_busy <= 1; state <= CAPTURE_2; end
                end
                CAPTURE_2: begin
                    r_n <= n;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    if ((r_n <= 65536)) state <= IF_TRUE_4;
                    else state <= IF_JOIN_5;
                end
                IF_TRUE_4: begin
                    res <= r_n;
                    state <= DONE;
                end
                IF_JOIN_5: begin
                    a <= 0;
                    state <= STEP_6;
                end
                STEP_6: begin
                    b <= 65536;
                    state <= STEP_7;
                end
                STEP_7: begin
                    i <= 131072;
                    state <= STEP_8;
                end
                STEP_8: begin
                    state <= WHILE_HEAD_9;
                end
                WHILE_HEAD_9: begin
                    if ((i <= r_n)) state <= WHILE_BODY_10;
                    else state <= WHILE_EXIT_11;
                end
                WHILE_BODY_10: begin
                    temp <= (a + b);
                    state <= STEP_12;
                end
                WHILE_EXIT_11: begin
                    res <= b;
                    state <= DONE;
                    state <= DONE;
                end
                STEP_12: begin
                    a <= b;
                    state <= STEP_13;
                end
                STEP_13: begin
                    b <= temp;
                    state <= STEP_14;
                end
                STEP_14: begin
                    i <= (i + 65536);
                    state <= STEP_15;
                end
                STEP_15: begin
                    state <= WHILE_HEAD_9;
                end
                DONE: begin
                    ap_done <= 1; ap_busy <= 0; state <= IDLE;
                end
            endcase
        end
    end
endmodule
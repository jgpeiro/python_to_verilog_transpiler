`default_nettype none
module nested_vl #(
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
    reg signed [WIDTH-1:0] r_n;
    reg signed [WIDTH-1:0] j;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, STEP_4, FOR_HEAD_5, FOR_BODY_6, FOR_INCR_7, FOR_EXIT_8, FOR_HEAD_9, FOR_BODY_10, FOR_INCR_11, FOR_EXIT_12, STEP_13, DONE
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
            r_n <= 0;
            j <= 0;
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
                    res <= 0;
                    state <= STEP_4;
                end
                STEP_4: begin
                    i <= 0;
                    state <= FOR_HEAD_5;
                end
                FOR_HEAD_5: begin
                    if (i < r_n) state <= FOR_BODY_6;
                    else state <= FOR_EXIT_8;
                end
                FOR_BODY_6: begin
                    j <= 0;
                    state <= FOR_HEAD_9;
                end
                FOR_INCR_7: begin
                    i <= i + 65536;
                    state <= FOR_HEAD_5;
                end
                FOR_EXIT_8: begin
                    res <= res;
                    state <= DONE;
                    state <= DONE;
                end
                FOR_HEAD_9: begin
                    if (j < r_n) state <= FOR_BODY_10;
                    else state <= FOR_EXIT_12;
                end
                FOR_BODY_10: begin
                    res <= (res + 65536);
                    state <= STEP_13;
                end
                FOR_INCR_11: begin
                    j <= j + 65536;
                    state <= FOR_HEAD_9;
                end
                FOR_EXIT_12: begin
                    state <= FOR_INCR_7;
                end
                STEP_13: begin
                    state <= FOR_INCR_11;
                end
                DONE: begin
                    ap_done <= 1; ap_busy <= 0; state <= IDLE;
                end
            endcase
        end
    end
endmodule
`default_nettype none
module count_step_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] limit,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] i;
    reg signed [WIDTH-1:0] r_limit;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, STEP_4, FOR_HEAD_5, FOR_BODY_6, FOR_INCR_7, FOR_EXIT_8, STEP_9, DONE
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
            r_limit <= 0;
            res <= 0;
        end else begin
            case (state)
                IDLE: begin
                    ap_busy <= 0;
                    ap_done <= 0;
                    if (ap_start) begin ap_busy <= 1; state <= CAPTURE_2; end
                end
                CAPTURE_2: begin
                    r_limit <= limit;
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
                    if (i < r_limit) state <= FOR_BODY_6;
                    else state <= FOR_EXIT_8;
                end
                FOR_BODY_6: begin
                    res <= (res + 65536);
                    state <= STEP_9;
                end
                FOR_INCR_7: begin
                    i <= i + 131072;
                    state <= FOR_HEAD_5;
                end
                FOR_EXIT_8: begin
                    res <= res;
                    state <= DONE;
                    state <= DONE;
                end
                STEP_9: begin
                    state <= FOR_INCR_7;
                end
                DONE: begin
                    ap_done <= 1; ap_busy <= 0; state <= IDLE;
                end
            endcase
        end
    end
endmodule
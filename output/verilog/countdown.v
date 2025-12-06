`default_nettype none
module countdown_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] start,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] r_start;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, STEP_4, WHILE_HEAD_5, WHILE_BODY_6, WHILE_EXIT_7, STEP_8, STEP_9, DONE
    } state_t;
    state_t state;

    // Sub-module Signals

    // Module Instances

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            r_start <= 0;
            res <= 0;
        end else begin
            case (state)
                IDLE: begin
                    ap_busy <= 0;
                    ap_done <= 0;
                    if (ap_start) begin ap_busy <= 1; state <= CAPTURE_2; end
                end
                CAPTURE_2: begin
                    r_start <= start;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    res <= 0;
                    state <= STEP_4;
                end
                STEP_4: begin
                    state <= WHILE_HEAD_5;
                end
                WHILE_HEAD_5: begin
                    if ((r_start > 0)) state <= WHILE_BODY_6;
                    else state <= WHILE_EXIT_7;
                end
                WHILE_BODY_6: begin
                    res <= (res + 65536);
                    state <= STEP_8;
                end
                WHILE_EXIT_7: begin
                    res <= res;
                    state <= DONE;
                    state <= DONE;
                end
                STEP_8: begin
                    r_start <= (r_start - 65536);
                    state <= STEP_9;
                end
                STEP_9: begin
                    state <= WHILE_HEAD_5;
                end
                DONE: begin
                    ap_done <= 1; ap_busy <= 0; state <= IDLE;
                end
            endcase
        end
    end
endmodule
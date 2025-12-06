`default_nettype none
module range_check_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] val,
    input wire signed [WIDTH-1:0] low,
    input wire signed [WIDTH-1:0] high,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] r_high;
    reg signed [WIDTH-1:0] r_low;
    reg signed [WIDTH-1:0] flag;
    reg signed [WIDTH-1:0] r_val;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, STEP_4, IF_TRUE_5, IF_JOIN_6, STEP_7, IF_TRUE_8, IF_JOIN_9, STEP_10, IF_TRUE_11, IF_JOIN_12, DONE
    } state_t;
    state_t state;

    // Sub-module Signals

    // Module Instances

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            r_high <= 0;
            r_low <= 0;
            flag <= 0;
            r_val <= 0;
            res <= 0;
        end else begin
            case (state)
                IDLE: begin
                    ap_busy <= 0;
                    ap_done <= 0;
                    if (ap_start) begin ap_busy <= 1; state <= CAPTURE_2; end
                end
                CAPTURE_2: begin
                    r_val <= val;
                    r_low <= low;
                    r_high <= high;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    flag <= 0;
                    state <= STEP_4;
                end
                STEP_4: begin
                    if ((r_val >= r_low)) state <= IF_TRUE_5;
                    else state <= IF_JOIN_6;
                end
                IF_TRUE_5: begin
                    flag <= (flag | 65536);
                    state <= STEP_7;
                end
                IF_JOIN_6: begin
                    if ((r_val <= r_high)) state <= IF_TRUE_8;
                    else state <= IF_JOIN_9;
                end
                STEP_7: begin
                    state <= IF_JOIN_6;
                end
                IF_TRUE_8: begin
                    flag <= (flag | 131072);
                    state <= STEP_10;
                end
                IF_JOIN_9: begin
                    if ((flag == 196608)) state <= IF_TRUE_11;
                    else state <= IF_JOIN_12;
                end
                STEP_10: begin
                    state <= IF_JOIN_9;
                end
                IF_TRUE_11: begin
                    res <= 65536;
                    state <= DONE;
                end
                IF_JOIN_12: begin
                    res <= 0;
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
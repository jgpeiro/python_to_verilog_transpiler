`default_nettype none
module max3_vl #(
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
    reg signed [WIDTH-1:0] m;
    reg signed [WIDTH-1:0] r_c;
    reg signed [WIDTH-1:0] r_b;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, STEP_4, IF_TRUE_5, IF_JOIN_6, STEP_7, IF_TRUE_8, IF_JOIN_9, STEP_10, DONE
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
            m <= 0;
            r_c <= 0;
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
                    r_c <= c;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    m <= r_a;
                    state <= STEP_4;
                end
                STEP_4: begin
                    if ((r_b > m)) state <= IF_TRUE_5;
                    else state <= IF_JOIN_6;
                end
                IF_TRUE_5: begin
                    m <= r_b;
                    state <= STEP_7;
                end
                IF_JOIN_6: begin
                    if ((r_c > m)) state <= IF_TRUE_8;
                    else state <= IF_JOIN_9;
                end
                STEP_7: begin
                    state <= IF_JOIN_6;
                end
                IF_TRUE_8: begin
                    m <= r_c;
                    state <= STEP_10;
                end
                IF_JOIN_9: begin
                    res <= m;
                    state <= DONE;
                    state <= DONE;
                end
                STEP_10: begin
                    state <= IF_JOIN_9;
                end
                DONE: begin
                    ap_done <= 1; ap_busy <= 0; state <= IDLE;
                end
            endcase
        end
    end
endmodule
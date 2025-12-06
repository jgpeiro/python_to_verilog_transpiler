`default_nettype none
module clamp_vl #(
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
    reg signed [WIDTH-1:0] r_val;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, IF_TRUE_4, IF_JOIN_5, IF_TRUE_6, IF_JOIN_7, DONE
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
                    if ((r_val < r_low)) state <= IF_TRUE_4;
                    else state <= IF_JOIN_5;
                end
                IF_TRUE_4: begin
                    res <= r_low;
                    state <= DONE;
                end
                IF_JOIN_5: begin
                    if ((r_val > r_high)) state <= IF_TRUE_6;
                    else state <= IF_JOIN_7;
                end
                IF_TRUE_6: begin
                    res <= r_high;
                    state <= DONE;
                end
                IF_JOIN_7: begin
                    res <= r_val;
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
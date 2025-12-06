`default_nettype none
module power_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] base,
    input wire signed [WIDTH-1:0] exp,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] r_base;
    reg signed [WIDTH-1:0] i;
    reg signed [WIDTH-1:0] r_exp;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, STEP_4, STEP_5, WHILE_HEAD_6, WHILE_BODY_7, WHILE_EXIT_8, WAIT_OP_9, NEXT_10, STEP_11, STEP_12, DONE
    } state_t;
    state_t state;

    // Sub-module Signals
    reg math_unit_0_start; wire math_unit_0_done;
    wire signed [WIDTH-1:0] math_unit_0_res;

    // Module Instances
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_0 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_0_start), .multiplicand(res), .multiplier(r_base), .product(math_unit_0_res), .valid_out(math_unit_0_done), .overflow()
    );

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            math_unit_0_start <= 0;
            r_base <= 0;
            i <= 0;
            r_exp <= 0;
            res <= 0;
        end else begin
            case (state)
                IDLE: begin
                    ap_busy <= 0;
                    ap_done <= 0;
                    if (ap_start) begin ap_busy <= 1; state <= CAPTURE_2; end
                end
                CAPTURE_2: begin
                    r_base <= base;
                    r_exp <= exp;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    res <= 65536;
                    state <= STEP_4;
                end
                STEP_4: begin
                    i <= 0;
                    state <= STEP_5;
                end
                STEP_5: begin
                    state <= WHILE_HEAD_6;
                end
                WHILE_HEAD_6: begin
                    if ((i < r_exp)) state <= WHILE_BODY_7;
                    else state <= WHILE_EXIT_8;
                end
                WHILE_BODY_7: begin
                    math_unit_0_start <= 1;
                    state <= WAIT_OP_9;
                end
                WHILE_EXIT_8: begin
                    res <= res;
                    state <= DONE;
                    state <= DONE;
                end
                WAIT_OP_9: begin
                    math_unit_0_start <= 0;
                    if (math_unit_0_done) begin
                        res <= math_unit_0_res;
                        state <= NEXT_10;
                    end
                end
                NEXT_10: begin
                    state <= STEP_11;
                end
                STEP_11: begin
                    i <= (i + 65536);
                    state <= STEP_12;
                end
                STEP_12: begin
                    state <= WHILE_HEAD_6;
                end
                DONE: begin
                    ap_done <= 1; ap_busy <= 0; state <= IDLE;
                end
            endcase
        end
    end
endmodule
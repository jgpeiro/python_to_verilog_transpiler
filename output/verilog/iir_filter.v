`default_nettype none
module iir_filter_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] x,
    input wire signed [WIDTH-1:0] y_prev,
    input wire signed [WIDTH-1:0] alpha,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] r_y_prev;
    reg signed [WIDTH-1:0] r_alpha;
    reg signed [WIDTH-1:0] t_1;
    reg signed [WIDTH-1:0] t_0;
    reg signed [WIDTH-1:0] r_x;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, WAIT_OP_4, NEXT_5, STEP_6, WAIT_OP_7, NEXT_8, STEP_9, DONE
    } state_t;
    state_t state;

    // Sub-module Signals
    reg math_unit_0_start; wire math_unit_0_done;
    wire signed [WIDTH-1:0] math_unit_0_res;
    reg math_unit_1_start; wire math_unit_1_done;
    wire signed [WIDTH-1:0] math_unit_1_res;

    // Module Instances
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_0 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_0_start), .multiplicand(r_alpha), .multiplier(r_x), .product(math_unit_0_res), .valid_out(math_unit_0_done), .overflow()
    );
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_1 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_1_start), .multiplicand((65536 - r_alpha)), .multiplier(r_y_prev), .product(math_unit_1_res), .valid_out(math_unit_1_done), .overflow()
    );

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            math_unit_0_start <= 0;
            math_unit_1_start <= 0;
            r_y_prev <= 0;
            r_alpha <= 0;
            t_1 <= 0;
            t_0 <= 0;
            r_x <= 0;
            res <= 0;
        end else begin
            case (state)
                IDLE: begin
                    ap_busy <= 0;
                    ap_done <= 0;
                    if (ap_start) begin ap_busy <= 1; state <= CAPTURE_2; end
                end
                CAPTURE_2: begin
                    r_x <= x;
                    r_y_prev <= y_prev;
                    r_alpha <= alpha;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    math_unit_0_start <= 1;
                    state <= WAIT_OP_4;
                end
                WAIT_OP_4: begin
                    math_unit_0_start <= 0;
                    if (math_unit_0_done) begin
                        t_0 <= math_unit_0_res;
                        state <= NEXT_5;
                    end
                end
                NEXT_5: begin
                    state <= STEP_6;
                end
                STEP_6: begin
                    math_unit_1_start <= 1;
                    state <= WAIT_OP_7;
                end
                WAIT_OP_7: begin
                    math_unit_1_start <= 0;
                    if (math_unit_1_done) begin
                        t_1 <= math_unit_1_res;
                        state <= NEXT_8;
                    end
                end
                NEXT_8: begin
                    state <= STEP_9;
                end
                STEP_9: begin
                    res <= (t_0 + t_1);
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
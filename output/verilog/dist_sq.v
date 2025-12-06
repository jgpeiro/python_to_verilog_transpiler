`default_nettype none
module dist_sq_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] x1,
    input wire signed [WIDTH-1:0] y1,
    input wire signed [WIDTH-1:0] x2,
    input wire signed [WIDTH-1:0] y2,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] dx;
    reg signed [WIDTH-1:0] r_x1;
    reg signed [WIDTH-1:0] dy;
    reg signed [WIDTH-1:0] r_x2;
    reg signed [WIDTH-1:0] t_1;
    reg signed [WIDTH-1:0] t_0;
    reg signed [WIDTH-1:0] r_y2;
    reg signed [WIDTH-1:0] r_y1;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, STEP_4, STEP_5, WAIT_OP_6, NEXT_7, STEP_8, WAIT_OP_9, NEXT_10, STEP_11, DONE
    } state_t;
    state_t state;

    // Sub-module Signals
    reg math_unit_0_start; wire math_unit_0_done;
    wire signed [WIDTH-1:0] math_unit_0_res;
    reg math_unit_1_start; wire math_unit_1_done;
    wire signed [WIDTH-1:0] math_unit_1_res;

    // Module Instances
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_0 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_0_start), .multiplicand(dx), .multiplier(dx), .product(math_unit_0_res), .valid_out(math_unit_0_done), .overflow()
    );
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_1 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_1_start), .multiplicand(dy), .multiplier(dy), .product(math_unit_1_res), .valid_out(math_unit_1_done), .overflow()
    );

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            math_unit_0_start <= 0;
            math_unit_1_start <= 0;
            dx <= 0;
            r_x1 <= 0;
            dy <= 0;
            r_x2 <= 0;
            t_1 <= 0;
            t_0 <= 0;
            r_y2 <= 0;
            r_y1 <= 0;
            res <= 0;
        end else begin
            case (state)
                IDLE: begin
                    ap_busy <= 0;
                    ap_done <= 0;
                    if (ap_start) begin ap_busy <= 1; state <= CAPTURE_2; end
                end
                CAPTURE_2: begin
                    r_x1 <= x1;
                    r_y1 <= y1;
                    r_x2 <= x2;
                    r_y2 <= y2;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    dx <= (r_x2 - r_x1);
                    state <= STEP_4;
                end
                STEP_4: begin
                    dy <= (r_y2 - r_y1);
                    state <= STEP_5;
                end
                STEP_5: begin
                    math_unit_0_start <= 1;
                    state <= WAIT_OP_6;
                end
                WAIT_OP_6: begin
                    math_unit_0_start <= 0;
                    if (math_unit_0_done) begin
                        t_0 <= math_unit_0_res;
                        state <= NEXT_7;
                    end
                end
                NEXT_7: begin
                    state <= STEP_8;
                end
                STEP_8: begin
                    math_unit_1_start <= 1;
                    state <= WAIT_OP_9;
                end
                WAIT_OP_9: begin
                    math_unit_1_start <= 0;
                    if (math_unit_1_done) begin
                        t_1 <= math_unit_1_res;
                        state <= NEXT_10;
                    end
                end
                NEXT_10: begin
                    state <= STEP_11;
                end
                STEP_11: begin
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
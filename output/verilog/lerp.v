`default_nettype none
module lerp_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] a,
    input wire signed [WIDTH-1:0] b,
    input wire signed [WIDTH-1:0] t,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] t_0;
    reg signed [WIDTH-1:0] r_a;
    reg signed [WIDTH-1:0] r_t;
    reg signed [WIDTH-1:0] r_b;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, WAIT_OP_4, NEXT_5, STEP_6, DONE
    } state_t;
    state_t state;

    // Sub-module Signals
    reg math_unit_0_start; wire math_unit_0_done;
    wire signed [WIDTH-1:0] math_unit_0_res;

    // Module Instances
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_0 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_0_start), .multiplicand((r_b - r_a)), .multiplier(r_t), .product(math_unit_0_res), .valid_out(math_unit_0_done), .overflow()
    );

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            math_unit_0_start <= 0;
            t_0 <= 0;
            r_a <= 0;
            r_t <= 0;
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
                    r_t <= t;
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
                    res <= (r_a + t_0);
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
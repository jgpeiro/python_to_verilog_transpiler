`default_nettype none
module pipeline_vl #(
    parameter WIDTH = 32, parameter FRAC_BITS = 16
)(
    input wire clk,
    input wire reset_n,
    input wire ap_start,
    output reg ap_busy,
    output reg ap_done,
    input wire signed [WIDTH-1:0] x,
    input wire signed [WIDTH-1:0] scale,
    input wire signed [WIDTH-1:0] offset,
    input wire signed [WIDTH-1:0] limit,
    output reg signed [WIDTH-1:0] res
);

    // Internal Registers
    reg signed [WIDTH-1:0] stage3;
    reg signed [WIDTH-1:0] r_limit;
    reg signed [WIDTH-1:0] r_offset;
    reg signed [WIDTH-1:0] stage2;
    reg signed [WIDTH-1:0] stage1;
    reg signed [WIDTH-1:0] r_x;
    reg signed [WIDTH-1:0] r_scale;

    // State Machine
    typedef enum logic [4-1:0] {
        IDLE, CAPTURE_2, EXEC_START_3, WAIT_OP_4, NEXT_5, STEP_6, STEP_7, STEP_8, IF_TRUE_9, IF_JOIN_10, DONE
    } state_t;
    state_t state;

    // Sub-module Signals
    reg math_unit_0_start; wire math_unit_0_done;
    wire signed [WIDTH-1:0] math_unit_0_res;

    // Module Instances
    fixed_point_multiplier #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) math_unit_0 (
        .clk(clk), .reset_n(reset_n), .valid_in(math_unit_0_start), .multiplicand(r_x), .multiplier(r_scale), .product(math_unit_0_res), .valid_out(math_unit_0_done), .overflow()
    );

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            ap_busy <= 0;
            ap_done <= 0;
            math_unit_0_start <= 0;
            stage3 <= 0;
            r_limit <= 0;
            r_offset <= 0;
            stage2 <= 0;
            stage1 <= 0;
            r_x <= 0;
            r_scale <= 0;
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
                    r_scale <= scale;
                    r_offset <= offset;
                    r_limit <= limit;
                    state <= EXEC_START_3;
                end
                EXEC_START_3: begin
                    math_unit_0_start <= 1;
                    state <= WAIT_OP_4;
                end
                WAIT_OP_4: begin
                    math_unit_0_start <= 0;
                    if (math_unit_0_done) begin
                        stage1 <= math_unit_0_res;
                        state <= NEXT_5;
                    end
                end
                NEXT_5: begin
                    state <= STEP_6;
                end
                STEP_6: begin
                    stage2 <= (stage1 + r_offset);
                    state <= STEP_7;
                end
                STEP_7: begin
                    stage3 <= (stage2 >>> 2);
                    state <= STEP_8;
                end
                STEP_8: begin
                    if ((stage3 > r_limit)) state <= IF_TRUE_9;
                    else state <= IF_JOIN_10;
                end
                IF_TRUE_9: begin
                    res <= r_limit;
                    state <= DONE;
                end
                IF_JOIN_10: begin
                    res <= stage3;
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
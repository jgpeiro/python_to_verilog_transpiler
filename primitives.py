PRIMITIVES_CODE = {
    "fixed_point_multiplier.v": """
module fixed_point_multiplier #(
    parameter WIDTH = 32,
    parameter FRAC_BITS = 16
)(
    input clk,
    input reset_n,
    input valid_in,
    input signed [WIDTH-1:0] multiplicand,
    input signed [WIDTH-1:0] multiplier,
    output reg signed [WIDTH-1:0] product,
    output reg overflow,
    output wire valid_out
);

    localparam EXT_WIDTH = 2*WIDTH;

    reg signed [EXT_WIDTH-1:0] acc;
    reg signed [WIDTH-1:0] mcand, mplier;
    reg [$clog2(WIDTH):0] count;
    reg busy;

    wire signed [EXT_WIDTH-1:0] mcand_ext = {{WIDTH{mcand[WIDTH-1]}}, mcand};
    wire last_bit = (count == WIDTH-1);
    wire signed [EXT_WIDTH-1:0] rounded = acc + (1 << (FRAC_BITS-1));

    wire start;
    assign start = valid_in;
    reg done;
    assign valid_out = done;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            acc <= 0;
            mcand <= 0;
            mplier <= 0;
            count <= 0;
            busy <= 0;
            product <= 0;
            overflow <= 0;
            done <= 0;
        end else begin
            done <= 0;

            if (start && !busy) begin
                // Initialize
                acc <= multiplier[0] ? {{WIDTH{multiplicand[WIDTH-1]}}, multiplicand} : 0;
                mcand <= multiplicand;
                mplier <= multiplier;
                count <= 1;
                busy <= 1;
            end else if (busy) begin
                // Shift-add algorithm
                if (last_bit) begin
                    // MSB: subtract for signed multiplication
                    if (mplier[WIDTH-1])
                        acc <= acc - (mcand_ext << (WIDTH-1));
                end else begin
                    if (mplier[count])
                        acc <= acc + (mcand_ext << count);
                end

                if (count == WIDTH) begin
                    // Output result
                    busy <= 0;
                    done <= 1;
                    
                    // Overflow detection and saturation
                    if (rounded[EXT_WIDTH-1:WIDTH+FRAC_BITS-1] != 
                        {(EXT_WIDTH-WIDTH-FRAC_BITS+1){rounded[WIDTH+FRAC_BITS-1]}}) begin
                        overflow <= 1;
                        product <= rounded[WIDTH+FRAC_BITS-1] ? 
                                   {1'b1, {(WIDTH-1){1'b0}}} : {1'b0, {(WIDTH-1){1'b1}}};
                    end else begin
                        overflow <= 0;
                        product <= rounded[WIDTH+FRAC_BITS-1:FRAC_BITS];
                    end
                end else begin
                    count <= count + 1;
                end
            end
        end
    end

endmodule""",

    "fixed_point_divider.v": """
module fixed_point_divider #(
    parameter WIDTH = 32,
    parameter FRAC_BITS = 16
)(
    input  clk,
    input  reset_n,
    input  valid_in,
    input  signed [WIDTH-1:0] dividend,
    input  signed [WIDTH-1:0] divisor,
    output reg signed [WIDTH-1:0] quotient,
    output reg overflow,
    output reg div_by_zero,
    output wire valid_out
);

    localparam EXT_WIDTH = WIDTH + FRAC_BITS;

    reg [EXT_WIDTH-1:0] rem, shifted_divd;
    reg [EXT_WIDTH-1:0] quot;
    reg [WIDTH-1:0] divs;
    reg result_sign;
    reg [$clog2(EXT_WIDTH+1):0] count;
    reg busy;

    wire [EXT_WIDTH-1:0] divs_ext = {{FRAC_BITS{1'b0}}, divs};
    wire [EXT_WIDTH:0] signed_quot = result_sign ? -$signed({1'b0, quot}) : {1'b0, quot};

    wire start;
    assign start = valid_in;
    reg done;
    assign valid_out = done;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            rem <= 0; shifted_divd <= 0; quot <= 0; divs <= 0;
            result_sign <= 0; count <= 0; busy <= 0;
            quotient <= 0; overflow <= 0; div_by_zero <= 0; done <= 0;
        end else begin
            done <= 0;

            if (start && !busy) begin
                if (divisor == 0) begin
                    quotient <= 0;
                    div_by_zero <= 1;
                    overflow <= 0;
                    done <= 1;
                end else begin
                    shifted_divd <= {(dividend[WIDTH-1] ? -dividend : dividend), {FRAC_BITS{1'b0}}};
                    divs <= divisor[WIDTH-1] ? -divisor : divisor;
                    result_sign <= dividend[WIDTH-1] ^ divisor[WIDTH-1];
                    rem <= 0;
                    quot <= 0;
                    count <= 0;
                    busy <= 1;
                    div_by_zero <= 0;
                end
            end else if (busy) begin
                // Non-restoring division step
                rem <= (rem << 1) | shifted_divd[EXT_WIDTH-1];
                shifted_divd <= shifted_divd << 1;

                if (((rem << 1) | shifted_divd[EXT_WIDTH-1]) >= divs_ext)
                    quot <= (quot << 1) | 1'b1;
                else
                    quot <= quot << 1;

                // Subtract if we set the bit
                if (((rem << 1) | shifted_divd[EXT_WIDTH-1]) >= divs_ext)
                    rem <= ((rem << 1) | shifted_divd[EXT_WIDTH-1]) - divs_ext;

                count <= count + 1;

                if (count == EXT_WIDTH ) begin
                    busy <= 0;
                    done <= 1;
                    
                    // Overflow check and saturation
                    if (signed_quot[EXT_WIDTH:WIDTH] != {(EXT_WIDTH-WIDTH+1){signed_quot[WIDTH-1]}}) begin
                        overflow <= 1;
                        quotient <= signed_quot[WIDTH-1] ? {1'b1, {(WIDTH-1){1'b0}}} : {1'b0, {(WIDTH-1){1'b1}}};
                    end else begin
                        overflow <= 0;
                        quotient <= signed_quot[WIDTH-1:0];
                    end
                end
            end
        end
    end
endmodule""",

    "fixed_point_sqrt.v": """
module fixed_point_sqrt #(
    parameter WIDTH = 32,
    parameter FRAC_BITS = 16
)(
    input clk,
    input reset_n,
    input valid_in,
    input signed [WIDTH-1:0] radicand,
    output reg signed [WIDTH-1:0] root,
    output reg overflow,
    output reg invalid,
    output wire valid_out
);

    localparam EXT_WIDTH = 2 * WIDTH;
    localparam ITERATIONS = (EXT_WIDTH + 1) / 2;

    reg [EXT_WIDTH-1:0] rem, root_acc, rad_shift;
    reg [$clog2(ITERATIONS+1):0] count;
    reg busy, neg_input;

    wire [1:0] next_pair = rad_shift[EXT_WIDTH-1:EXT_WIDTH-2];
    wire [EXT_WIDTH-1:0] rem_shifted = (rem << 2) | next_pair;
    wire [EXT_WIDTH-1:0] trial = (root_acc << 2) | 1;

    wire start;
    assign start = valid_in;
    reg done;
    assign valid_out = done;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            rem <= 0; root_acc <= 0; rad_shift <= 0;
            count <= 0; busy <= 0; neg_input <= 0;
            root <= 0; overflow <= 0; invalid <= 0; done <= 0;
        end else begin
            done <= 0;

            if (start && !busy) begin
                if (radicand[WIDTH-1]) begin
                    // Negative input - invalid
                    root <= 0;
                    invalid <= 1;
                    overflow <= 0;
                    done <= 1;
                end else begin
                    rad_shift <= {radicand, {(WIDTH + FRAC_BITS){1'b0}}};
                    rem <= 0;
                    root_acc <= 0;
                    count <= 0;
                    busy <= 1;
                    neg_input <= 0;
                end
            end else if (busy) begin
                // Digit-by-digit sqrt algorithm
                rad_shift <= rad_shift << 2;

                if (rem_shifted >= trial) begin
                    rem <= rem_shifted - trial;
                    root_acc <= (root_acc << 1) | 1;
                end else begin
                    rem <= rem_shifted;
                    root_acc <= root_acc << 1;
                end

                count <= count + 1;

                if (count == ITERATIONS - 1) begin
                    busy <= 0;
                    done <= 1;
                    invalid <= 0;

                    // Check overflow
                    if (|root_acc[EXT_WIDTH-1:WIDTH]) begin
                        overflow <= 1;
                        root <= {1'b0, {(WIDTH-1){1'b1}}};
                    end else begin
                        overflow <= 0;
                        root <= root_acc[WIDTH-1:0];
                    end
                end
            end
        end
    end
endmodule""",
}
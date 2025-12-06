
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
endmodule
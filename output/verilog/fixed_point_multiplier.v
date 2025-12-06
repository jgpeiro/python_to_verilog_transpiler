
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

endmodule
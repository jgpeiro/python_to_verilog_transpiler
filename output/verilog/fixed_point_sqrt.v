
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
endmodule
```verilog
`timescale 1ns/1ps

module dsp_unit (
    input  wire        clk,
    input  wire        reset,

    // Input sample
    input  wire        sample_valid,
    input  wire signed [7:0] sample_in,

    // FIR coefficients
    input  wire signed [7:0] coeff0,
    input  wire signed [7:0] coeff1,
    input  wire signed [7:0] coeff2,
    input  wire signed [7:0] coeff3,

    // Output
    output reg         output_valid,
    output reg signed [19:0] sample_out
);

    // ============================================================
    // Delay Registers
    // ============================================================

    reg signed [7:0] sample0;
    reg signed [7:0] sample1;
    reg signed [7:0] sample2;
    reg signed [7:0] sample3;

    // ============================================================
    // MAC Accumulator
    // ============================================================

    reg signed [19:0] accumulator;

    // ============================================================
    // FIR Filter
    //
    // y[n] = x[n]*h[0] +
    //        x[n-1]*h[1] +
    //        x[n-2]*h[2] +
    //        x[n-3]*h[3]
    // ============================================================

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            sample0 <= 8'sd0;
            sample1 <= 8'sd0;
            sample2 <= 8'sd0;
            sample3 <= 8'sd0;

            accumulator <= 20'sd0;

            sample_out <= 20'sd0;

            output_valid <= 1'b0;

        end

        else begin

            output_valid <= 1'b0;

            if (sample_valid) begin

                // ------------------------------------------------
                // Shift previous samples
                // ------------------------------------------------

                sample3 <= sample2;
                sample2 <= sample1;
                sample1 <= sample0;
                sample0 <= sample_in;

                // ------------------------------------------------
                // Multiply and Accumulate
                // ------------------------------------------------

                accumulator <=
                      (sample_in * coeff0)
                    + (sample0   * coeff1)
                    + (sample1   * coeff2)
                    + (sample2   * coeff3);

                // ------------------------------------------------
                // Filter Output
                // ------------------------------------------------

                sample_out <=
                      (sample_in * coeff0)
                    + (sample0   * coeff1)
                    + (sample1   * coeff2)
                    + (sample2   * coeff3);

                output_valid <= 1'b1;

            end

        end

    end

endmodule
```

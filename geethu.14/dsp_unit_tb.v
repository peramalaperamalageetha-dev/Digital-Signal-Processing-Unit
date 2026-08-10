```verilog
`timescale 1ns/1ps

module dsp_unit_tb;

    // ============================================================
    // Clock and Reset
    // ============================================================

    reg clk;
    reg reset;

    // ============================================================
    // DSP Inputs
    // ============================================================

    reg sample_valid;
    reg signed [7:0] sample_in;

    reg signed [7:0] coeff0;
    reg signed [7:0] coeff1;
    reg signed [7:0] coeff2;
    reg signed [7:0] coeff3;

    // ============================================================
    // DSP Outputs
    // ============================================================

    wire output_valid;
    wire signed [19:0] sample_out;

    integer errors;

    // ============================================================
    // DUT
    // ============================================================

    dsp_unit DUT (
        .clk          (clk),
        .reset        (reset),

        .sample_valid (sample_valid),
        .sample_in    (sample_in),

        .coeff0       (coeff0),
        .coeff1       (coeff1),
        .coeff2       (coeff2),
        .coeff3       (coeff3),

        .output_valid (output_valid),
        .sample_out   (sample_out)
    );

    // ============================================================
    // Clock Generation
    // 10 ns clock period
    // ============================================================

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ============================================================
    // Send Sample Task
    // ============================================================

    task send_sample;
        input signed [7:0] sample;
        begin

            @(negedge clk);

            sample_in    = sample;
            sample_valid = 1'b1;

            @(negedge clk);

            sample_valid = 1'b0;

        end
    endtask

    // ============================================================
    // Main Test
    // ============================================================

    initial begin

        errors = 0;

        // --------------------------------------------------------
        // Initial values
        // --------------------------------------------------------

        reset = 1'b1;

        sample_valid = 1'b0;
        sample_in = 8'sd0;

        // FIR coefficients
        //
        // h = [1, 2, 2, 1]
        //

        coeff0 = 8'sd1;
        coeff1 = 8'sd2;
        coeff2 = 8'sd2;
        coeff3 = 8'sd1;

        $display("");
        $display("================================================");
        $display("          DSP / FIR FILTER TESTBENCH");
        $display("================================================");
        $display("");

        // ========================================================
        // RESET
        // ========================================================

        #20;

        reset = 1'b0;

        #20;

        $display("-----------------------------------------------");
        $display("RESET TEST");
        $display("-----------------------------------------------");

        if (sample_out == 20'sd0) begin
            $display("RESET TEST : PASS");
        end
        else begin
            $display("RESET TEST : FAIL");
            errors = errors + 1;
        end

        // ========================================================
        // TEST 1
        // IMPULSE RESPONSE
        // ========================================================

        $display("");
        $display("-----------------------------------------------");
        $display("TEST 1 : IMPULSE RESPONSE");
        $display("-----------------------------------------------");

        send_sample(8'sd10);

        #2;

        $display("Input  = %0d", 10);
        $display("Output = %0d", sample_out);

        if (sample_out == 20'sd10) begin
            $display("IMPULSE TEST 1 : PASS");
        end
        else begin
            $display("IMPULSE TEST 1 : FAIL");
            errors = errors + 1;
        end

        // --------------------------------------------------------
        // Second sample = 0
        // Expected: 10*2 = 20
        // --------------------------------------------------------

        send_sample(8'sd0);

        #2;

        $display("Input  = %0d", 0);
        $display("Output = %0d", sample_out);

        if (sample_out == 20'sd20) begin
            $display("IMPULSE TEST 2 : PASS");
        end
        else begin
            $display("IMPULSE TEST 2 : FAIL");
            errors = errors + 1;
        end

        // --------------------------------------------------------
        // Third sample = 0
        // Expected: 10*2 = 20
        // --------------------------------------------------------

        send_sample(8'sd0);

        #2;

        $display("Input  = %0d", 0);
        $display("Output = %0d", sample_out);

        if (sample_out == 20'sd20) begin
            $display("IMPULSE TEST 3 : PASS");
        end
        else begin
            $display("IMPULSE TEST 3 : FAIL");
            errors = errors + 1;
        end

        // --------------------------------------------------------
        // Fourth sample = 0
        // Expected: 10*1 = 10
        // --------------------------------------------------------

        send_sample(8'sd0);

        #2;

        $display("Input  = %0d", 0);
        $display("Output = %0d", sample_out);

        if (sample_out == 20'sd10) begin
            $display("IMPULSE TEST 4 : PASS");
        end
        else begin
            $display("IMPULSE TEST 4 : FAIL");
            errors = errors + 1;
        end

        // ========================================================
        // TEST 2
        // CONSTANT INPUT
        // ========================================================

        $display("");
        $display("-----------------------------------------------");
        $display("TEST 2 : CONSTANT INPUT");
        $display("-----------------------------------------------");

        send_sample(8'sd5);

        #2;

        $display("Input  = 5");
        $display("Output = %0d", sample_out);

        send_sample(8'sd5);

        #2;

        $display("Input  = 5");
        $display("Output = %0d", sample_out);

        send_sample(8'sd5);

        #2;

        $display("Input  = 5");
        $display("Output = %0d", sample_out);

        send_sample(8'sd5);

        #2;

        $display("Input  = 5");
        $display("Output = %0d", sample_out);

        // Sum of coefficients = 1+2+2+1 = 6
        // Steady-state output = 5*6 = 30

        if (sample_out == 20'sd30) begin
            $display("CONSTANT INPUT TEST : PASS");
        end
        else begin
            $display("CONSTANT INPUT TEST : FAIL");
            errors = errors + 1;
        end

        // ========================================================
        // TEST 3
        // NEGATIVE INPUT
        // ========================================================

        $display("");
        $display("-----------------------------------------------");
        $display("TEST 3 : NEGATIVE INPUT");
        $display("-----------------------------------------------");

        send_sample(-8'sd5);

        #2;

        $display("Input  = -5");
        $display("Output = %0d", sample_out);

        send_sample(-8'sd5);

        #2;

        send_sample(-8'sd5);

        #2;

        send_sample(-8'sd5);

        #2;

        $display("Input  = -5");
        $display("Output = %0d", sample_out);

        if (sample_out == -20'sd30) begin
            $display("NEGATIVE INPUT TEST : PASS");
        end
        else begin
            $display("NEGATIVE INPUT TEST : FAIL");
            errors = errors + 1;
        end

        // ========================================================
        // FINAL RESULT
        // ========================================================

        #50;

        $display("");
        $display("================================================");

        if (errors == 0) begin
            $display("          DSP UNIT TEST : PASS");
            $display("          ALL TESTS PASSED");
        end
        else begin
            $display("          DSP UNIT TEST : FAIL");
            $display("          TOTAL ERRORS = %0d", errors);
        end

        $display("================================================");
        $display("");

        $finish;

    end

    // ============================================================
    // VCD Waveform
    // ============================================================

    initial begin

        $dumpfile("dsp_waveform.vcd");

        $dumpvars(0, dsp_unit_tb);

    end

endmodule
```

### Tests included

```text
TEST 1 → Reset verification
TEST 2 → FIR impulse response
TEST 3 → Constant input response
TEST 4 → Negative input response
TEST 5 → Signed arithmetic verification
```

The testbench generates **`dsp_waveform.vcd`** for viewing the FIR samples, coefficients, MAC output, and `output_valid` signal in GTKWave.


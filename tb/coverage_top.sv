`timescale 1ns/1ps

module coverage_top #(
    parameter EXTENDED = 0
);
    apb_tb #(.DEMO_MODE(1)) demo();
    apb_tb #(.DEMO_MODE(0)) bank();
    wire patterns_passed;

    generate
        if (EXTENDED) begin : extended
            apb_patterns_tb patterns();
            assign patterns_passed = patterns.passed;
        end else begin : baseline
            assign patterns_passed = 1'b1;
        end
    endgenerate

    initial begin
        #2000;
        if (demo.passed !== 1'b1 || bank.passed !== 1'b1 || patterns_passed !== 1'b1)
            $fatal(1, "APB tests did not pass");
        $finish;
    end
endmodule

`timescale 1ns/1ps
`include "profile.svh"

module apb_tb;
    parameter DEMO_MODE = 0;
    reg pclk = 0, presetn = 0;
    always #10 pclk = ~pclk;

    wire psel, penable, pwrite, pready, pslverr;
    wire [31:0] paddr, pwdata, prdata;
    apb_master master(.*);
    apb_slave #(.DEMO_MODE(DEMO_MODE)) slave(.*);

    reg [31:0] expected [0:3];
    reg passed = 0;

    task reset_bus;
        presetn = 0;
        repeat (3) @(negedge pclk);
        presetn = 1;
    endtask

    initial begin
        if (DEMO_MODE)
            $dumpfile("lab2_demo.vcd");
        else
            $dumpfile("lab2_bank.vcd");
        $dumpvars(0, apb_tb);

        reset_bus();
        if (DEMO_MODE) begin
            master.transfer(1, 0, 32'h12345678, 0, 0);
            master.transfer(0, 0, 0, 32'hAAAA_AAAA, 0);
            master.transfer(1, 0, 32'h00000001, 0, 0);
            master.transfer(0, 0, 0, 32'h5555_5555, 0);
            master.transfer(1, 4, 32'h7890ABCD, 0, 0);
            master.transfer(0, 4, 0, 32'h7890ABCD, 0);
            master.transfer(0, 0, 0, 32'h5555_5555, 0);
            reset_bus();
            master.transfer(0, 0, 0, 32'hAAAA_AAAA, 0);
        end else begin
            expected[0] = `PROFILE_NUMBER;
            expected[1] = `PROFILE_DATE;
            expected[2] = `PROFILE_SURNAME;
            expected[3] = `PROFILE_GIVEN_NAME;
            $display("APB profile: group number %0d", expected[0]);
            for (int index = 0; index < 4; index++) begin
                master.transfer(0, 4 * index, 0, 0, 0);
                master.transfer(1, 4 * index, expected[index], 0, 0);
            end
            // The invalid addresses must not alias valid words.
            master.transfer(1, 32'h100, 32'hDEADBEEF, 0, 1);
            master.transfer(0, 3, 0, 0, 1);
            for (int index = 0; index < 4; index++)
                master.transfer(0, 4 * index, 0, expected[index], 0);
            reset_bus();
            for (int index = 0; index < 4; index++)
                master.transfer(0, 4 * index, 0, 0, 0);
        end
        $display("PASS lab2 DEMO_MODE=%0d", DEMO_MODE);
        passed = 1;
    end

    initial #5000 $fatal(1, "Timeout");
endmodule

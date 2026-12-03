`timescale 1ns/1ps

module apb_patterns_tb;
    reg pclk = 0, presetn = 0;
    always #10 pclk = ~pclk;

    wire psel, penable, pwrite, pready, pslverr;
    wire [31:0] paddr, pwdata, prdata;
    apb_master master(.*);
    apb_slave #(.DEMO_MODE(0)) slave(.*);
    reg passed = 0;

    initial begin
        $dumpfile("lab2_patterns.vcd");
        $dumpvars(0, apb_patterns_tb);

        repeat (3) @(negedge pclk);
        presetn = 1;

        for (int index = 0; index < 4; index++)
            master.transfer(1, 4 * index, 32'hFFFF_FFFF, 0, 0);
        for (int index = 0; index < 4; index++)
            master.transfer(0, 4 * index, 0, 32'hFFFF_FFFF, 0);

        // This address must not alias the register at 0xC.
        master.transfer(1, 32'hFFFF_FFFC, 0, 0, 1);
        master.transfer(0, 32'hFFFF_FFFC, 0, 0, 1);
        master.transfer(0, 32'h0000_000C, 0, 32'hFFFF_FFFF, 0);

        for (int index = 0; index < 4; index++)
            master.transfer(1, 4 * index, 0, 0, 0);
        for (int index = 0; index < 4; index++)
            master.transfer(0, 4 * index, 0, 0, 0);

        $display("PASS lab2 patterns");
        passed = 1;
    end

    initial #5000 $fatal(1, "Pattern test timeout");
endmodule

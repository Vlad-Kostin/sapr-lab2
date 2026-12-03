`timescale 1ns/1ps

module apb_master(
    input pclk,
    output reg psel = 0, penable = 0, pwrite = 0,
    output reg [31:0] paddr = 0, pwdata = 0,
    input pready, pslverr,
    input [31:0] prdata
);
    task transfer(input wr, input [31:0] addr, data, expected,
                  input expect_error);
        begin
            @(negedge pclk);
            psel = 1; penable = 0; pwrite = wr;
            paddr = addr; pwdata = data;
            @(posedge pclk);
            if (pready !== 1'b0 || pslverr !== 1'b0)
                $fatal(1, "Invalid APB response during SETUP");
            @(negedge pclk);
            penable = 1;
            do @(posedge pclk); while (!pready);
            if (pslverr !== expect_error || (!wr && prdata !== expected))
                $fatal(1, "Bad response: addr=%h data=%h error=%b", addr, prdata, pslverr);
            @(negedge pclk);
            psel = 0; penable = 0;
        end
    endtask
endmodule

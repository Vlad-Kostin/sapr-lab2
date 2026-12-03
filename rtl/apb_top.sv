`timescale 1ns/1ps

// Synthesizable top level of the APB slave device.
module apb_top #(
    parameter DEMO_MODE = 0
)(
    input pclk, presetn, psel, penable, pwrite,
    input [31:0] paddr, pwdata,
    output pready, pslverr,
    output [31:0] prdata
);
    apb_slave #(.DEMO_MODE(DEMO_MODE)) slave_inst (.*);
endmodule

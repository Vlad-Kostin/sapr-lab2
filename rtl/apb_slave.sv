module apb_slave #(
    parameter DEMO_MODE = 0
)(
    input pclk, presetn, psel, penable, pwrite,
    input [31:0] paddr, pwdata,
    output pready, pslverr,
    output reg [31:0] prdata
);
    reg [31:0] register_with_some_name, date_value, surname, given_name;
    wire valid = paddr == 0 || paddr == 4 || paddr == 8 || paddr == 12;

    // A transfer is completed on the rising edge in the ACCESS phase.
    assign pready = presetn && psel && penable;
    assign pslverr = pready && !valid;

    always @* begin
        prdata = 0;
        if (pready && !pwrite)
            case (paddr)
                0: prdata = register_with_some_name;
                4: prdata = date_value;
                8: prdata = surname;
                12: prdata = given_name;
                default: prdata = 0;
            endcase
    end

    always @(posedge pclk or negedge presetn)
        if (!presetn) begin
            register_with_some_name <= DEMO_MODE ? 32'hAAAA_AAAA : 0;
            date_value <= 0;
            surname <= 0;
            given_name <= 0;
        end else if (pready && pwrite) begin
            case (paddr)
                0: register_with_some_name <= DEMO_MODE
                      ? (pwdata[0] ? 32'h5555_5555 : 32'hAAAA_AAAA) : pwdata;
                4: date_value <= pwdata;
                8: surname <= pwdata;
                12: given_name <= pwdata;
            endcase
        end

    // synthesis translate_off
    always @(posedge pclk)
        if (pready)
            $display("%0t APB %s addr=%08h data=%08h error=%b",
                     $time, pwrite ? "WRITE" : " READ", paddr,
                     pwrite ? pwdata : prdata, pslverr);
    // synthesis translate_on
endmodule

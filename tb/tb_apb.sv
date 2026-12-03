`timescale 1ns/1ps

// Самопроверяющийся testbench для варианта 9, дата 03.12.2026.
module tb_apb;

    localparam logic [31:0] DEVICE_BASE = 32'h7000_0000;
    localparam logic [31:0] NUMBER      = 32'd9;          // Нечётное число: бит 0 равен 1.
    localparam logic [31:0] DATE_BCD    = 32'h0312_2026;  // 03.12.2026 в BCD.
    localparam logic [31:0] SURNAME     = 32'h4B4F_5354;  // KOST в ASCII.
    localparam logic [31:0] FIRST_NAME  = 32'h564C_4144;  // VLAD в ASCII.

    logic        pclk;
    logic        presetn;
    logic        start;
    logic        write;
    logic [31:0] addr;
    logic [31:0] wdata;
    logic        busy;
    logic        done;
    logic [31:0] rdata;
    logic        slverr;
    integer      errors;
    logic [31:0] read_value;

    apb_top dut (.*); // SystemVerilog .* соединяет одноимённые порты и сигналы.

    always #10ns pclk = ~pclk; // Период тактового сигнала равен 20 нс.

    // Команда записи: выдаём start и дожидаемся импульса done.
    task automatic apb_write(input logic [31:0] address,
                             input logic [31:0] data);
        begin
            @(posedge pclk);
            while (busy) @(posedge pclk);
            addr  <= address;
            wdata <= data;
            write <= 1'b1;
            start <= 1'b1;
            @(posedge pclk);
            start <= 1'b0;
            wait (done);
            if (slverr) begin
                $error("WRITE error at 0x%08h", address);
                errors = errors + 1;
            end
            @(posedge pclk);
        end
    endtask

    // Команда чтения: возвращаем данные и сравниваем их с эталоном отдельно.
    task automatic apb_read(input  logic [31:0] address,
                            output logic [31:0] data);
        begin
            @(posedge pclk);
            while (busy) @(posedge pclk);
            addr  <= address;
            write <= 1'b0;
            start <= 1'b1;
            @(posedge pclk);
            start <= 1'b0;
            wait (done);
            data = rdata;
            if (slverr) begin
                $error("READ error at 0x%08h", address);
                errors = errors + 1;
            end
            @(posedge pclk);
        end
    endtask

    // Самопроверка увеличивает счётчик ошибок при любом несовпадении.
    task automatic check_value(input logic [31:0] expected,
                               input logic [31:0] actual,
                               input string       register_name);
        begin
            if (actual !== expected) begin
                $error("%s: expected=0x%08h actual=0x%08h",
                       register_name, expected, actual);
                errors = errors + 1;
            end else begin
                $display("PASS %-24s actual=0x%08h", register_name, actual);
            end
        end
    endtask

    initial begin
        // VCD пригоден для просмотра фаз SETUP и ACCESS в графическом симуляторе.
        $dumpfile("apb_wave.vcd");
        $dumpvars(0, tb_apb);

        pclk    = 1'b0;
        presetn = 1'b0;
        start   = 1'b0;
        write   = 1'b0;
        addr    = 32'b0;
        wdata   = 32'b0;
        errors  = 0;

        repeat (4) @(posedge pclk);
        presetn <= 1'b1;
        repeat (2) @(posedge pclk);

        // Четыре операции, непосредственно требуемые заданием.
        apb_write(DEVICE_BASE + 32'h0, NUMBER);
        apb_read (DEVICE_BASE + 32'h0, read_value);
        check_value(32'h5555_5555, read_value, "number 9 -> special");

        apb_write(DEVICE_BASE + 32'h4, DATE_BCD);
        apb_read (DEVICE_BASE + 32'h4, read_value);
        check_value(DATE_BCD, read_value, "date 03.12.2026");

        apb_write(DEVICE_BASE + 32'h8, SURNAME);
        apb_read (DEVICE_BASE + 32'h8, read_value);
        check_value(SURNAME, read_value, "surname KOST");

        apb_write(DEVICE_BASE + 32'hC, FIRST_NAME);
        apb_read (DEVICE_BASE + 32'hC, read_value);
        check_value(FIRST_NAME, read_value, "name VLAD");

        // Дополнительно проверяем вторую ветвь специального регистра.
        apb_write(DEVICE_BASE + 32'h0, 32'd8); // Чётное число: бит 0 равен 0.
        apb_read (DEVICE_BASE + 32'h0, read_value);
        check_value(32'hAAAA_AAAA, read_value, "even -> special");

        // Возвращаем значение, соответствующее варианту 9, в конец теста.
        apb_write(DEVICE_BASE + 32'h0, NUMBER);
        apb_read (DEVICE_BASE + 32'h0, read_value);
        check_value(32'h5555_5555, read_value, "final variant 9");

        repeat (3) @(posedge pclk);
        if (errors == 0)
            $display("TEST PASSED: all APB read-back checks completed successfully.");
        else
            $display("TEST FAILED: %0d error(s).", errors);

        $finish;
    end

    // Аварийное завершение не позволяет тесту зависнуть при неисправном DUT.
    initial begin
        #10000ns;
        $fatal(1, "TEST TIMEOUT");
    end

endmodule

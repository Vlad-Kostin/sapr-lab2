`timescale 1ns/1ps

// Верхний уровень: соединяет командный интерфейс, APB master и APB slave.
module apb_top (
    input  logic        pclk,     // Общий тактовый сигнал.
    input  logic        presetn,  // Общий сброс с активным нулём.
    input  logic        start,    // Команда начала транзакции.
    input  logic        write,    // Тип команды: запись или чтение.
    input  logic [31:0] addr,     // Адрес команды.
    input  logic [31:0] wdata,    // Данные команды записи.
    output logic        busy,     // Мастер выполняет команду.
    output logic        done,     // Команда завершена.
    output logic [31:0] rdata,    // Результат команды чтения.
    output logic        slverr    // Признак ошибочного обращения.
);

    // Внутренние проводники образуют шину APB между двумя модулями.
    logic [31:0] paddr;
    logic [31:0] pwdata;
    logic        pwrite;
    logic        psel;
    logic        penable;
    logic [31:0] prdata;
    logic        pready;
    logic        pslverr;

    // Именованное подключение портов уменьшает вероятность ошибки соединения.
    apb_master master_inst (
        .pclk(pclk), .presetn(presetn),
        .start(start), .write(write), .addr(addr), .wdata(wdata),
        .busy(busy), .done(done), .rdata(rdata), .slverr(slverr),
        .paddr(paddr), .pwdata(pwdata), .pwrite(pwrite),
        .psel(psel), .penable(penable),
        .prdata(prdata), .pready(pready), .pslverr(pslverr)
    );

    apb_slave slave_inst (
        .pclk(pclk), .presetn(presetn),
        .paddr(paddr), .pwdata(pwdata),
        .psel(psel), .penable(penable), .pwrite(pwrite),
        .pready(pready), .pslverr(pslverr), .prdata(prdata)
    );

endmodule

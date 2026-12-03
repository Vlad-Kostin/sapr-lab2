`timescale 1ns/1ps

// APB master: преобразует одиночную команду start в транзакцию APB.
module apb_master (
    input  logic        pclk,     // Тактовый сигнал APB.
    input  logic        presetn,  // Асинхронный сброс с активным нулём.
    input  logic        start,    // Запрос на запуск одной транзакции.
    input  logic        write,    // 1 — запись, 0 — чтение.
    input  logic [31:0] addr,     // Адрес регистра ведомого устройства.
    input  logic [31:0] wdata,    // Данные, передаваемые при записи.
    output logic        busy,     // Транзакция ещё выполняется.
    output logic        done,     // Однотактовый импульс завершения.
    output logic [31:0] rdata,    // Данные, полученные при чтении.
    output logic        slverr,   // Ошибка, возвращённая ведомым устройством.

    output logic [31:0] paddr,    // Адрес на шине APB.
    output logic [31:0] pwdata,   // Данные записи на шине APB.
    output logic        pwrite,   // Направление передачи на шине APB.
    output logic        psel,     // Выбор ведомого устройства.
    output logic        penable,  // Фаза ACCESS транзакции APB.
    input  logic [31:0] prdata,   // Данные чтения от ведомого устройства.
    input  logic        pready,   // Готовность ведомого устройства.
    input  logic        pslverr   // Ошибка обращения к ведомому устройству.
);

    // Три состояния соответствуют ожиданию, SETUP и ACCESS.
    typedef enum logic [1:0] {IDLE, SETUP, ACCESS} state_t;
    state_t state;

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            state   <= IDLE;       // После сброса мастер свободен.
            paddr   <= 32'b0;      // Обнуляем адрес шины.
            pwdata  <= 32'b0;      // Обнуляем данные записи.
            pwrite  <= 1'b0;       // По умолчанию выбрано чтение.
            psel    <= 1'b0;       // Ведомое устройство не выбрано.
            penable <= 1'b0;       // Фаза ACCESS выключена.
            busy    <= 1'b0;       // Признак занятости снят.
            done    <= 1'b0;       // Импульс завершения снят.
            rdata   <= 32'b0;      // Результат чтения обнулён.
            slverr  <= 1'b0;       // Признак ошибки очищен.
        end else begin
            done <= 1'b0;          // done действует только один такт.
            case (state)
                IDLE: begin
                    psel    <= 1'b0;
                    penable <= 1'b0;
                    if (start) begin
                        paddr   <= addr;    // Фиксируем адрес до конца обмена.
                        pwdata  <= wdata;   // Фиксируем записываемые данные.
                        pwrite  <= write;   // Фиксируем тип операции.
                        psel    <= 1'b1;    // Начинаем фазу SETUP.
                        penable <= 1'b0;
                        busy    <= 1'b1;
                        slverr  <= 1'b0;
                        state   <= SETUP;
                    end
                end
                SETUP: begin
                    penable <= 1'b1;        // Следующий такт — фаза ACCESS.
                    state   <= ACCESS;
                end
                ACCESS: begin
                    if (pready) begin       // Завершаем обмен только по PREADY.
                        psel    <= 1'b0;
                        penable <= 1'b0;
                        busy    <= 1'b0;
                        done    <= 1'b1;
                        rdata   <= prdata;  // Сохраняем результат чтения.
                        slverr  <= pslverr;
                        state   <= IDLE;
                    end
                    // При PREADY=0 все управляющие сигналы удерживаются.
                end
                default: begin
                    state   <= IDLE;        // Безопасное восстановление FSM.
                    psel    <= 1'b0;
                    penable <= 1'b0;
                    busy    <= 1'b0;
                end
            endcase
        end
    end

endmodule

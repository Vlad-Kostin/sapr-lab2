`timescale 1ns/1ps

// APB slave с четырьмя 32-разрядными регистрами и нулевым временем ожидания.
module apb_slave (
    input  logic        pclk,     // Тактовый сигнал APB.
    input  logic        presetn,  // Асинхронный сброс с активным нулём.
    input  logic [31:0] paddr,    // Полный адрес обращения.
    input  logic [31:0] pwdata,   // Данные, принимаемые при записи.
    input  logic        psel,     // Ведомое устройство выбрано.
    input  logic        penable,  // Признак фазы ACCESS.
    input  logic        pwrite,   // 1 — запись, 0 — чтение.
    output logic        pready,   // Устройство готово завершить передачу.
    output logic        pslverr,  // Признак обращения по неверному адресу.
    output logic [31:0] prdata    // Данные, возвращаемые при чтении.
);

    logic [31:0] register_with_some_name; // Специальный регистр со смещением 0x0.
    logic [31:0] date_register;           // Дата в BCD-представлении, смещение 0x4.
    logic [31:0] surname_register;        // ASCII-код фамилии, смещение 0x8.
    logic [31:0] name_register;           // ASCII-код имени, смещение 0xC.

    // Передача без wait states: ответ формируется в каждой фазе ACCESS.
    always_comb begin
        pready = psel && penable;
    end

    // Комбинационный выбор данных чтения по младшему байту адреса.
    always_comb begin
        case (paddr[7:0])
            8'h00:   prdata = register_with_some_name;
            8'h04:   prdata = date_register;
            8'h08:   prdata = surname_register;
            8'h0C:   prdata = name_register;
            default: prdata = 32'b0;
        endcase
    end

    // Ошибка выставляется только при активном обращении к другому смещению.
    always_comb begin
        pslverr = psel && penable &&
                  (paddr[7:0] != 8'h00) && (paddr[7:0] != 8'h04) &&
                  (paddr[7:0] != 8'h08) && (paddr[7:0] != 8'h0C);
    end

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            register_with_some_name <= 32'b0; // Начальное значение регистра 0x0.
            date_register           <= 32'b0; // Начальное значение регистра 0x4.
            surname_register        <= 32'b0; // Начальное значение регистра 0x8.
            name_register           <= 32'b0; // Начальное значение регистра 0xC.
        end else if (psel && penable && pready) begin
            if (pwrite) begin
                // Неблокирующие присваивания обновляют регистры одновременно.
                case (paddr[7:0])
                    8'h00: begin
                        // Младший бит PWDATA выбирает требуемую константу.
                        if (pwdata[0] == 1'b0)
                            register_with_some_name <= 32'hAAAA_AAAA;
                        else
                            register_with_some_name <= 32'h5555_5555;
                        $display("[%0t] APB WRITE addr=0x%08h data=0x%08h: register_with_some_name <= %s",
                                 $time, paddr, pwdata,
                                 pwdata[0] ? "32'h5555_5555" : "32'hAAAA_AAAA");
                    end
                    8'h04: begin
                        date_register <= pwdata;
                        $display("[%0t] APB WRITE addr=0x%08h data=0x%08h: date_register",
                                 $time, paddr, pwdata);
                    end
                    8'h08: begin
                        surname_register <= pwdata;
                        $display("[%0t] APB WRITE addr=0x%08h data=0x%08h: surname_register",
                                 $time, paddr, pwdata);
                    end
                    8'h0C: begin
                        name_register <= pwdata;
                        $display("[%0t] APB WRITE addr=0x%08h data=0x%08h: name_register",
                                 $time, paddr, pwdata);
                    end
                    default:
                        $display("[%0t] APB WRITE ERROR addr=0x%08h", $time, paddr);
                endcase
            end else begin
                // Сообщение фиксирует адрес и данные каждой операции чтения.
                $display("[%0t] APB READ addr=0x%08h data=0x%08h%s",
                         $time, paddr, prdata, pslverr ? " ERROR" : "");
            end
        end
    end

endmodule

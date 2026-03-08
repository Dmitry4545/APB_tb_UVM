`timescale 1ns/1ps

module apb_system_tb;

    parameter ADDR_WIDTH = 32;
    parameter DATA_WIDTH = 32;

    logic                    clk;
    logic                    rst_n;

    logic                    t_start;
    logic                    t_write;
    logic [ADDR_WIDTH-1:0]   t_addr;
    logic [DATA_WIDTH-1:0]   t_wdata;
    logic [DATA_WIDTH-1:0]   t_rdata;
    logic                    t_done;

    wire [ADDR_WIDTH-1:0]    paddr;
    wire                     psel;
    wire                     penable;
    wire                     pwrite;
    wire [DATA_WIDTH-1:0]    pwdata;
    wire [DATA_WIDTH-1:0]    prdata;
    wire                     pready;
    wire                     pslverr;

    
    apb_master #(ADDR_WIDTH, DATA_WIDTH) master_inst (
        .PCLK(clk), .PRESETn(rst_n),
        .trans_start(t_start), .trans_write(t_write),
        .trans_addr(t_addr),   .trans_wdata(t_wdata),
        .trans_rdata(t_rdata), .trans_done(t_done),
        .PADDR(paddr), .PSEL(psel), .PENABLE(penable),
        .PWRITE(pwrite), .PWDATA(pwdata), .PRDATA(prdata),
        .PREADY(pready), .PSLVERR(pslverr)
    );

    // 2. Экземпляр APB Slave
    apb_slave #(ADDR_WIDTH, DATA_WIDTH) slave_inst (
        .PCLK(clk), .PRESETn(rst_n),
        .PADDR(paddr), .PSEL(psel), .PENABLE(penable),
        .PWRITE(pwrite), .PWDATA(pwdata), .PRDATA(prdata),
        .PREADY(pready), .PSLVERR(pslverr)
    );

    // Генерация тактового сигнала (100 МГц)
    always #5 clk = ~clk;

    // Процедура тестирования
    initial begin
        // Инициализация
        clk = 0;
        rst_n = 0;
        t_start = 0; t_write = 0; t_addr = 0; t_wdata = 0;

        // Сброс
        repeat(2) @(posedge clk);
        rst_n = 1;
        repeat(2) @(posedge clk);

        // --- ТЕСТ 1: Запись в регистр 0x8 ---
        $display("[%0t] Starting Write Transaction...", $time);
        @(posedge clk);
        t_addr  = 32'h8;      // Адрес reg_data0
        t_wdata = 32'hABCDE;  // Тестовые данные
        t_write = 1;          // Операция записи
        t_start = 1;          // Пуск
        
        @(posedge clk);
        t_start = 0;          // Снимаем старт, ждем завершения
        
        wait(t_done);
        $display("[%0t] Write Done!", $time);

        repeat(2) @(posedge clk);

        // --- ТЕСТ 2: Чтение из регистра 0x8 ---
        $display("[%0t] Starting Read Transaction...", $time);
        @(posedge clk);
        t_addr  = 32'h8;
        t_write = 0;          // Операция чтения
        t_start = 1;
        
        @(posedge clk);
        t_start = 0;

        wait(t_done);
        $display("[%0t] Read Done! Data received: %h", $time, t_rdata);

        if (t_rdata === 32'hABCDE)
            $display("SUCCESS: Data matches!");
        else
            $display("ERROR: Data mismatch! Expected ABCDE, got %h", t_rdata);

        repeat(5) @(posedge clk);
        $finish;
    end
    
    initial begin
        $dumpfile("apb_test.vcd");
        $dumpvars(0, apb_system_tb);
    end

endmodule

module apb_slave #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input  wire                    PCLK,
    input  wire                    PRESETn,

    input  wire [ADDR_WIDTH-1:0]   PADDR,
    input  wire                    PSEL,
    input  wire                    PENABLE,
    input  wire                    PWRITE,
    input  wire [DATA_WIDTH-1:0]   PWDATA,
    output reg  [DATA_WIDTH-1:0]   PRDATA,
    output wire                    PREADY,
    output wire                    PSLVERR
);

    reg [DATA_WIDTH-1:0] reg_ctrl;   // Offset 0x0
    reg [DATA_WIDTH-1:0] reg_status; // Offset 0x4
    reg [DATA_WIDTH-1:0] reg_data0;  // Offset 0x8
    reg [DATA_WIDTH-1:0] reg_data1;  // Offset 0xC

    // Slave всегда готов к работе (0 задержек)
    assign PREADY  = 1'b1;
    // Ошибки не генерируются
    assign PSLVERR = 1'b0;

    // Логика записи (Write)
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            reg_ctrl   <= 32'h0;
            reg_status <= 32'h0;
            reg_data0  <= 32'h0;
            reg_data1  <= 32'h0;
        end 
        else if (PSEL && PENABLE && PWRITE) begin
            case (PADDR[3:0]) // Декодирование по младшим битам адреса
                4'h0: reg_ctrl  <= PWDATA;
                4'h4: reg_status<= PWDATA;
                4'h8: reg_data0 <= PWDATA;
                4'hC: reg_data1 <= PWDATA;
            endcase
        end
    end

    // Логика чтения (Read)
    always_comb begin
        if (PSEL && !PWRITE) begin
            case (PADDR[3:0])
                4'h0:    PRDATA = reg_ctrl;
                4'h4:    PRDATA = reg_status;
                4'h8:    PRDATA = reg_data0;
                4'hC:    PRDATA = reg_data1;
                default: PRDATA = 32'hDEADBEEF; // Для отладки неверных адресов
            endcase
        end else begin
            PRDATA = 32'h0;
        end
    end

endmodule

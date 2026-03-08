module apb_master #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input  wire                    PCLK,
    input  wire                    PRESETn,

    input  wire                    trans_start, 
    input  wire                    trans_write, 
    input  wire [ADDR_WIDTH-1:0]   trans_addr,
    input  wire [DATA_WIDTH-1:0]   trans_wdata,
    output reg  [DATA_WIDTH-1:0]   trans_rdata,
    output reg                     trans_done,  
    output reg  [ADDR_WIDTH-1:0]   PADDR,
    output reg                     PWRITE,
    output reg                     PSEL,
    output reg                     PENABLE,
    output reg  [DATA_WIDTH-1:0]   PWDATA,
    input  wire [DATA_WIDTH-1:0]   PRDATA,
    input  wire                    PREADY,
    input  wire                    PSLVERR
);

    typedef enum logic [1:0] {
        IDLE   = 2'b00,
        SETUP  = 2'b01,
        ACCESS = 2'b10
    } state_t;

    state_t current_state, next_state;

    // Логика переходов
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    // Комбинаторная логика состояний
    always_comb begin
        next_state = current_state;
        case (current_state)
            IDLE:   if (trans_start) next_state = SETUP;
            SETUP:  next_state = ACCESS;
            ACCESS: if (PREADY)      next_state = IDLE;
            default:                 next_state = IDLE;
        endcase
    end

    // Управление выходными сигналами шины
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PADDR      <= 0;
            PWRITE     <= 0;
            PSEL       <= 0;
            PENABLE    <= 0;
            PWDATA     <= 0;
            trans_done <= 0;
        end else begin
            case (next_state)
                IDLE: begin
                    PSEL       <= 0;
                    PENABLE    <= 0;
                    trans_done <= (current_state == ACCESS && PREADY);
                end
                
                SETUP: begin
                    PADDR      <= trans_addr;
                    PWRITE     <= trans_write;
                    PSEL       <= 1;
                    PENABLE    <= 0;
                    PWDATA     <= trans_wdata;
                    trans_done <= 0;
                end
                
                ACCESS: begin
                    PENABLE    <= 1;
                    if (PREADY && !PWRITE)
                        trans_rdata <= PRDATA;
                end
            endcase
        end
    end

endmodule

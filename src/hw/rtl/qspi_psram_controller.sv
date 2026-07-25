// All reads/writes must be ended by raising chip enable
// high immediately afterwards


module qspi_psram_controller #(
    parameter int READ_LATENCY = 2,
    parameter int ADDR_WIDTH = 8,
    parameter int DATA_WIDTH = 8
)(
    input wire clk,
    input wire rst_n,

    output wire clk_s,
    output wire ce_n,
    output reg sio[4]
);
    localparam int RSTENC = 8'h66;
    localparam int RSTC = 8'h99;

    typedef enum logic [2:0] { RST_EN, RST, IDLE, SETUP, READ, WRITE } state_t;
    state_t cur_state, next_state;

    typedef enum logic [1:0] { NO_CMD, LO, HI } cmd_state_t;
    cmd_state_t cmd_state;

    assign ce_n = rst_n ? 1'b0 : 1'b1;
    assign clk_s = rst_n ? clk : 1'b0;

    reg [7:0] cur_cmd;
    always @(posedge clk) begin
        if (!rst_n) begin
           next_state <= RST_EN;
        end else begin
            case (cur_state)
                RST_EN: begin
                    cur_cmd <= RSTENC;
                    cmd_state <= HI;
                end
                RST: begin
                    cur_cmd <= RSTC;
                    cmd_state <= HI;
                default:
                    ; // Do nothing
            endcase
        end
    end

endmodule


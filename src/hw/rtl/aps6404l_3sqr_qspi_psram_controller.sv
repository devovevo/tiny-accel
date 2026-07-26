// All reads/writes must be ended by raising chip enable
// high immediately afterwards

// We accept a len as well since we can do burst mode
// extremely faster than otherwise

module aps6404l_3sqr_qspi_psram_controller #(
    parameter int READ_LATENCY = 6,
    parameter int ADDR_WIDTH = 24,
    parameter int DATA_WIDTH = 8
)(
    input logic clk,
    input logic rst_n,

    input valid_i,
    input we_i,
    input [ADDR_WIDTH-1:0] addr_i,
    input [DATA_WIDTH-1:0] wdata_i,
    output logic ready_o,
    output logic [DATA_WIDTH-1:0] rdata_o,
    output logic valid_o,

    output logic clk_s_o,
    output logic ce_n_o,
    input logic [3:0] sio_i,
    output logic [3:0] sio_o,
    output logic sio_oe_o
);
    localparam logic[DATA_WIDTH-1:0] CMD_QSPI_EXIT    = 8'hF5;
    localparam logic[DATA_WIDTH-1:0] CMD_RESET_EN     = 8'h66;
    localparam logic[DATA_WIDTH-1:0] CMD_RESET        = 8'h99;
    localparam logic[DATA_WIDTH-1:0] CMD_QSPI_EN      = 8'h35;
    localparam logic[DATA_WIDTH-1:0] CMD_TOGGLE_WRAP  = 8'hC0;
    localparam logic[DATA_WIDTH-1:0] CMD_QW_READ      = 8'hEB;
    localparam logic[DATA_WIDTH-1:0] CMD_QW_WRITE     = 8'h38;

    assign clk_s_o = rst_n ? clk : 1'b0;

    typedef enum logic [3:0] {
        ST_RESET_QSPI_EXIT, ST_RESET_EN, ST_RESET, ST_QSPI_ENABLE,
        ST_TOGGLE_WRAP, ST_IDLE, ST_SEND_READ, ST_SEND_RADDR,
        ST_READ_WAIT, ST_READ_DATA, ST_SEND_WRITE, ST_SEND_WADDR,
        ST_WRITE_DATA
    } state_e;
    state_e state_q, state_d;

    logic [ADDR_WIDTH-1:0] out_data_q, out_data_d;
    logic [DATA_WIDTH-1:0] in_data_q, in_data_d;
    logic [4:0] count_q, count_d;
    logic sio_write_q, sio_write_d;

    assign rdata_o = in_data_q;

    logic [4:0] read_count_q, read_count_d;

    logic [ADDR_WIDTH-1:0] addr_q, addr_d;
    logic [DATA_WIDTH-1:0] data_q, data_d;

    logic qspi_q, qspi_d;
    wire [4:0] count_decr = qspi_q ? 4 : 1;

    // Logic for writing/reading to/from SIO
    // State now just puts data in the corresponding
    // shift register, sets count, and polls for it
    // to hit the desired value
    always_comb begin
        ce_n_o = 1'b0;
        sio_oe_o = 1'b0;

        sio_o = 4'b0000;
        sio_write_d = 1'b1;

        state_d = state_q;
        ready_o = 1'b0;
        valid_o = 0;

        addr_d = '0;
        data_d = '0;

        out_data_d = out_data_q;
        in_data_d = in_data_q;
        count_d = count_q;
        read_count_d = read_count_q;
        qspi_d = qspi_q;

        if (count_q != 5'b0) begin
            if (sio_write_q) begin
                sio_oe_o = 1;

                if (qspi_q) begin
                    sio_o[3:0] = out_data_q[ADDR_WIDTH-1:ADDR_WIDTH-4];
                    out_data_d = {out_data_q[ADDR_WIDTH-5:0], 4'b0};
                end else begin
                    sio_o[0] = out_data_q[ADDR_WIDTH-1];
                    out_data_d = {out_data_q[ADDR_WIDTH-2:0], 1'b0};
                end
            end else begin
                if (qspi_q) begin
                    in_data_d = {in_data_d[DATA_WIDTH-5:0], sio_i[3:0]};
                end else begin
                    in_data_d = {in_data_d[DATA_WIDTH-2:0], sio_i[0]};
                end
            end

            count_d = count_q - count_decr;
        end

        unique case(state_q)
            ST_RESET_QSPI_EXIT: begin
                if (count_q == count_decr) begin
                    qspi_d = 1'b0;
                    out_data_d = ADDR_WIDTH'(CMD_RESET_EN);
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_RESET_EN;
                end
            end
            ST_RESET_EN: begin
                if (count_q == count_decr) begin
                    out_data_d = ADDR_WIDTH'(CMD_RESET);
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_RESET;
                end
            end
            ST_RESET: begin
                if (count_q == count_decr) begin
                    out_data_d = ADDR_WIDTH'(CMD_QSPI_EN);
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_QSPI_ENABLE;
                end
            end
            ST_QSPI_ENABLE: begin
                if (count_q == count_decr) begin
                    qspi_d = 1'b1;
                    out_data_d = ADDR_WIDTH'(CMD_TOGGLE_WRAP);
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_TOGGLE_WRAP;
                end
            end
            ST_TOGGLE_WRAP: begin
                if (count_q == count_decr) begin
                    state_d = ST_IDLE;
                end
            end
            ST_IDLE: begin
                ce_n_o = 1'b1;
                sio_write_d = 1'b0;
                ready_o = 1'b1;

                if (valid_i) begin
                    addr_d = addr_i;
                    data_d = wdata_i;

                    out_data_d = we_i ? ADDR_WIDTH'(CMD_QW_WRITE) : ADDR_WIDTH'(CMD_QW_READ);
                    count_d = 5'(DATA_WIDTH);
                    state_d = we_i ? ST_SEND_WRITE : ST_SEND_READ;
                end
            end
            ST_SEND_WRITE, ST_SEND_READ: begin
                if (count_q == count_decr) begin
                    out_data_d = addr_q;
                    count_d = 5'(ADDR_WIDTH);
                    state_d = state_q == ST_SEND_WRITE ? ST_SEND_WADDR : ST_SEND_RADDR;
                end
            end
            ST_SEND_WADDR: begin
                if (count_q == count_decr) begin
                    out_data_d = {16'b0, data_q};
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_WRITE_DATA;
                end
            end
            ST_SEND_RADDR: begin
                if (count_q == count_decr) begin
                    state_d = ST_READ_WAIT;
                    read_count_d = 5'(READ_LATENCY);
                end
            end
            ST_READ_WAIT: begin
                read_count_d = read_count_q - 1;
                if (read_count_q == 1) begin
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_READ_DATA;
                end
            end
            ST_READ_DATA: begin
                sio_write_d = 1'b0;
                if (count_q == count_decr) begin
                    valid_o = 1'b1;
                    state_d = ST_IDLE;
                end
            end
            ST_WRITE_DATA: begin
                if (count_q == count_decr) begin
                    valid_o = 1'b1;
                    state_d = ST_IDLE;
                end
            end
            default:
                ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state_q         <= ST_RESET_QSPI_EXIT;
            out_data_q      <= ADDR_WIDTH'(CMD_QSPI_EXIT);
            in_data_q       <= '0;
            count_q         <= 5'(DATA_WIDTH);
            read_count_q    <= '0;
            sio_write_q     <= 1'b1;
            qspi_q          <= 1'b1;
            addr_q          <= '0;
            data_q          <= '0;
        end else begin
            state_q         <= state_d;
            out_data_q      <= out_data_d;
            in_data_q       <= in_data_d;
            count_q         <= count_d;
            read_count_q    <= read_count_d;
            sio_write_q     <= sio_write_d;
            qspi_q          <= qspi_d;
            addr_q          <= addr_d;
            data_q          <= data_d;
        end
    end
endmodule

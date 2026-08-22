// All reads/writes must be ended by raising chip enable
// high immediately afterwards

module aps6404l_3sqr_qspi_psram_controller #(
    parameter integer READ_LATENCY = 6,
    parameter integer ADDR_WIDTH = 24,
    parameter integer DATA_WIDTH = 8,
    parameter integer CPH_DUR = 3,
    parameter integer CHD_DUR = 1,
    parameter integer RESET_DUR = 10
)(
    input clk,
    input rst_n,

    wishbone_if.target bus,

    output logic sclk_en_o,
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

    wire _unused_sel = bus.sel;

    logic [4:0] delay_count_q, delay_count_d;
    logic ce_n_d, ce_n_q;

    assign ce_n_o = ce_n_q;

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

    assign bus.data_miso = in_data_q;

    logic [ADDR_WIDTH-1:0] addr_q, addr_d;
    logic [DATA_WIDTH-1:0] data_q, data_d;

    logic qspi_q, qspi_d;
    wire [4:0] count_decr = qspi_q ? 4 : 1;

    // Logic for writing/reading to/from SIO
    // State now just puts data in the corresponding
    // shift register, sets count, and polls for it
    // to hit the desired value
    always_comb begin
        ce_n_d = ce_n_q;
        sio_oe_o = 1'b0;

        sio_o = 4'b0000;
        sio_write_d = 1'b1;

        state_d = state_q;
        bus.stall = 1'b1;
        bus.ack = 0;
        bus.err = 0;

        addr_d = addr_q;
        data_d = data_q;

        out_data_d = out_data_q;
        in_data_d = in_data_q;
        count_d = count_q;
        delay_count_d = delay_count_q;
        qspi_d = qspi_q;

        if (delay_count_q != 5'b0) begin
            delay_count_d = delay_count_q - 1;
            if (delay_count_q == 1) begin
                ce_n_d = 1'b0;
            end
        end

        if (count_q != 5'b0 && delay_count_q == 5'b0) begin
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
                    in_data_d = {in_data_q[DATA_WIDTH-5:0], sio_i[3:0]};
                end else begin
                    in_data_d = {in_data_q[DATA_WIDTH-2:0], sio_i[0]};
                end
            end

            count_d = count_q - count_decr;
        end

        unique case(state_q)
            ST_RESET_QSPI_EXIT: begin
                if (count_q == count_decr) begin
                    qspi_d = 1'b0;

                    out_data_d[ADDR_WIDTH-1:ADDR_WIDTH-DATA_WIDTH] = CMD_RESET_EN;
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_RESET_EN;

                    delay_count_d = 5'(CHD_DUR);
                    ce_n_d = 1'b1;
                end
            end
            ST_RESET_EN: begin
                if (count_q == count_decr) begin
                    out_data_d[ADDR_WIDTH-1:ADDR_WIDTH-DATA_WIDTH] = CMD_RESET;
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_RESET;

                    delay_count_d = 5'(CHD_DUR);
                    ce_n_d = 1'b1;
                end
            end
            ST_RESET: begin
                if (count_q == count_decr) begin
                    out_data_d[ADDR_WIDTH-1:ADDR_WIDTH-DATA_WIDTH] = CMD_QSPI_EN;
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_QSPI_ENABLE;

                    delay_count_d = 5'(RESET_DUR);
                    ce_n_d = 1'b1;
                end
            end
            ST_QSPI_ENABLE: begin
                if (count_q == count_decr) begin
                    qspi_d = 1'b1;
                    out_data_d[ADDR_WIDTH-1:ADDR_WIDTH-DATA_WIDTH] = CMD_TOGGLE_WRAP;
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_TOGGLE_WRAP;

                    delay_count_d = 5'(CHD_DUR);
                    ce_n_d = 1'b1;
                end
            end
            ST_TOGGLE_WRAP: begin
                if (count_q == count_decr) begin
                    state_d = ST_IDLE;

                    delay_count_d = 5'(CHD_DUR);
                    ce_n_d = 1'b1;
                end
            end
            ST_IDLE: begin
                ce_n_d = 1'b1;
                sio_write_d = 1'b0;
                bus.stall = 1'b0;

                if (bus.cyc && bus.stb) begin
                    ce_n_d = 1'b0;
                    sio_write_d = 1'b1;

                    addr_d = bus.addr;
                    data_d = bus.data_mosi;
                    out_data_d[ADDR_WIDTH-1:ADDR_WIDTH-DATA_WIDTH] = bus.we ?
                        CMD_QW_WRITE : CMD_QW_READ;
                    count_d = 5'(DATA_WIDTH);
                    state_d = bus.we ? ST_SEND_WRITE : ST_SEND_READ;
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
                    out_data_d[ADDR_WIDTH-1:ADDR_WIDTH-DATA_WIDTH] = data_q;
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_WRITE_DATA;
                end
            end
            ST_SEND_RADDR: begin
                if (count_q == count_decr) begin
                    state_d = ST_READ_WAIT;
                    delay_count_d = 5'(READ_LATENCY);
                end
            end
            ST_READ_WAIT: begin
                sio_write_d = 1'b0;
                if (delay_count_q == 1) begin
                    count_d = 5'(DATA_WIDTH);
                    state_d = ST_READ_DATA;
                end
            end
            ST_READ_DATA: begin
                sio_write_d = 1'b0;
                if (count_q == 0) begin
                    bus.ack = 1'b1;
                    state_d = ST_IDLE;

                    delay_count_d = 5'(CPH_DUR);
                    ce_n_d = 1'b1;
                end
            end
            ST_WRITE_DATA: begin
                if (count_q == count_decr) begin
                    bus.ack = 1'b1;
                    state_d = ST_IDLE;

                    delay_count_d = 5'(CPH_DUR);
                    ce_n_d = 1'b1;
                end
            end
            default:
                ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            sclk_en_o       <= 1'b0;
            ce_n_q          <= 1'b1;
            state_q         <= ST_RESET_QSPI_EXIT;
            out_data_q[ADDR_WIDTH-1:ADDR_WIDTH-DATA_WIDTH] <= CMD_QSPI_EXIT;
            in_data_q       <= '0;
            count_q         <= 5'(DATA_WIDTH);
            delay_count_q   <= 5'(RESET_DUR);
            sio_write_q     <= 1'b1;
            qspi_q          <= 1'b1;
            addr_q          <= '0;
            data_q          <= '0;
        end else begin
            sclk_en_o       <= 1'b1;
            ce_n_q          <= ce_n_d;
            state_q         <= state_d;
            out_data_q      <= out_data_d;
            in_data_q       <= in_data_d;
            count_q         <= count_d;
            delay_count_q   <= delay_count_d;
            sio_write_q     <= sio_write_d;
            qspi_q          <= qspi_d;
            addr_q          <= addr_d;
            data_q          <= data_d;
        end
    end
endmodule

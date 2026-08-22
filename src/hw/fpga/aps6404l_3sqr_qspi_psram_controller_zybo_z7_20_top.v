/**
 * GPIO Bit Mapping:
 * gpio_io_i[15:0]  : bus_addr
 * gpio_io_i[23:16] : bus_data_mosi
 * gpio_io_i[24]    : bus_we
 * gpio_io_i[25]    : valid (CPU trigger on 0 -> 1 transition)
 *
 * gpio_io_o[7:0]   : bus_data_miso
 * gpio_io_o[8]     : bus_ack
 * gpio_io_o[9]     : bus_err
 * gpio_io_o[10]    : bus_stall
 * gpio_io_o[31:11] : 21'b0
 */

module aps6404l_3sqr_qspi_psram_controller_zybo_z7_20_top #(
    parameter integer ADDR_WIDTH = 24,
    parameter integer DATA_WIDTH = 8,
    parameter integer SEL_WIDTH  = DATA_WIDTH / 8
)(
    input  wire        clk,
    input  wire        rst_n,

    input  wire [31:0] gpio_io_i,
    output wire [31:0] gpio_io_o,

    output wire        ce_n_o,

    // SIO split signals for ILA probing & external IOBUF connection
    output wire [3:0]  sio_o,
    input  wire [3:0]  sio_i,
    output wire        sio_oe_o,

    output wire        flashe_n_o,
    output wire        rambe_n_o,

    output wire        sclk
);

    reg cyc_q, stb_q, stall_q, err_q, ack_q;
    reg [DATA_WIDTH-1:0] data_miso_q;
    reg valid_d1;

    wire valid_posedge = gpio_io_i[25] && !valid_d1;

    assign gpio_io_o = {21'b0, stall_q, err_q, ack_q, data_miso_q};

    wire [DATA_WIDTH-1:0] wb_data_miso;
    wire                  wb_ack;
    wire                  wb_err;
    wire                  wb_stall;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_d1    <= 1'b0;
            cyc_q       <= 1'b0;
            stb_q       <= 1'b0;
            stall_q     <= 1'b0;
            err_q       <= 1'b0;
            ack_q       <= 1'b0;
            data_miso_q <= {DATA_WIDTH{1'b0}};
        end else begin
            valid_d1 <= gpio_io_i[25];

            // 0 -> 1 edge detection on valid
            if (valid_posedge && !cyc_q) begin
                cyc_q <= 1'b1;
                stb_q <= 1'b1;
                ack_q <= 1'b0;
            end

            // Clear cyc/stb and latch result on ack
            if (wb_ack && cyc_q) begin
                cyc_q       <= 1'b0;
                stb_q       <= 1'b0;
                ack_q       <= 1'b1;
                err_q       <= wb_err;
                stall_q     <= wb_stall;
                data_miso_q <= wb_data_miso;
            end
        end
    end

    wire ce_n, sclk_en;

    // Instantiate flat wrapper
    aps6404l_3sqr_qspi_psram_controller_flat #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) psram_flat_inst (
        .clk           (clk),
        .rst_n         (rst_n),
        .bus_addr      ({8'b0, gpio_io_i[15:0]}),
        .bus_sel       (1'b1),
        .bus_data_mosi (gpio_io_i[23:16]),
        .bus_data_miso (wb_data_miso),
        .bus_cyc       (cyc_q),
        .bus_stb       (stb_q),
        .bus_we        (gpio_io_i[24]),
        .bus_ack       (wb_ack),
        .bus_err       (wb_err),
        .bus_stall     (wb_stall),
        .sclk_en_o     (sclk_en),
        .ce_n_o        (ce_n),
        .sio_i         (sio_i),
        .sio_o         (sio_o),
        .sio_oe_o      (sio_oe_o)
    );

    OBUF ce_n_obuf_inst (
        .I(ce_n),
        .O(ce_n_o)
    );

    OBUF flashe_n_obuf_inst (
        .I(1'b1),
        .O(flashe_n_o)
    );

    OBUF rambe_n_obuf_inst (
        .I(1'b1),
        .O(rambe_n_o)
    );

    ODDR oddr_sclk_inst (
        .Q(sclk),
        .C(clk),
        .CE(sclk_en),
        .D1(1'b0),
        .D2(1'b1),
        .R(1'b0),
        .S(1'b0)
    );

endmodule

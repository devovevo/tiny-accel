module aps6404l_3sqr_qspi_psram_controller_flat #(
    parameter integer READ_LATENCY = 6,
    parameter integer ADDR_WIDTH   = 24,
    parameter integer DATA_WIDTH   = 8,
    parameter integer SEL_WIDTH    = DATA_WIDTH / 8,
    parameter integer CPH_DUR      = 3,
    parameter integer CHD_DUR      = 1,
    parameter integer RESET_DUR    = 10
)(
    input  logic                  clk,
    input  logic                  rst_n,

    // Flat Wishbone Target Ports
    input  logic [ADDR_WIDTH-1:0] bus_addr,
    input  logic [SEL_WIDTH-1:0]  bus_sel,
    input  logic [DATA_WIDTH-1:0] bus_data_mosi,
    output logic [DATA_WIDTH-1:0] bus_data_miso,
    input  logic                  bus_cyc,
    input  logic                  bus_stb,
    input  logic                  bus_we,
    output logic                  bus_ack,
    output logic                  bus_err,
    output logic                  bus_stall,

    // QSPI / Hardware Ports
    output logic                  sclk_en_o,
    output logic                  ce_n_o,
    input  logic [3:0]            sio_i,
    output logic [3:0]            sio_o,
    output logic                  sio_oe_o
);

    // Instantiate SystemVerilog interface internally
    wishbone_if #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) bus ();

    // Bridge flat inputs -> interface
    assign bus.addr      = bus_addr;
    assign bus.sel       = bus_sel;
    assign bus.data_mosi  = bus_data_mosi;
    assign bus.cyc       = bus_cyc;
    assign bus.stb       = bus_stb;
    assign bus.we        = bus_we;

    // Bridge interface outputs -> flat outputs
    assign bus_data_miso = bus.data_miso;
    assign bus_ack       = bus.ack;
    assign bus_err       = bus.err;
    assign bus_stall     = bus.stall;

    // Instantiate core controller
    aps6404l_3sqr_qspi_psram_controller #(
        .READ_LATENCY (READ_LATENCY),
        .ADDR_WIDTH   (ADDR_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH),
        .CPH_DUR      (CPH_DUR),
        .CHD_DUR      (CHD_DUR),
        .RESET_DUR    (RESET_DUR)
    ) psram_core (
        .clk       (clk),
        .rst_n     (rst_n),
        .bus       (bus),
        .sclk_en_o (sclk_en_o),
        .ce_n_o    (ce_n_o),
        .sio_i     (sio_i),
        .sio_o     (sio_o),
        .sio_oe_o  (sio_oe_o)
    );

endmodule

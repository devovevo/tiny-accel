module tb_aps6404l_3sqr_qspi_psram_controller #(
    parameter int ADDR_WIDTH = 24,
    parameter int DATA_WIDTH = 8
)(
    input  logic                  clk,
    input  logic                  rst_n,

    // Flattened ports ONLY on the C++ boundary
    input logic                   bus_valid,
    input  logic                  bus_we,
    input  logic [ADDR_WIDTH-1:0] bus_addr,
    input  logic [DATA_WIDTH-1:0] bus_wdata,
    output logic                  bus_ready,
    output logic [DATA_WIDTH-1:0] bus_rdata,
    output logic                  bus_rvalid,

    output logic                  sclk_en_o,
    output logic                  ce_n_o,
    input  logic [3:0]            sio_i,
    output logic [3:0]            sio_o,
    output logic                  sio_oe_o
);

    // Create the interface instance inside the wrapper
    bus_if #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) bus ();

    // Bridge flat inputs -> interface
    assign bus.valid = bus_valid;
    assign bus.we    = bus_we;
    assign bus.addr  = bus_addr;
    assign bus.wdata = bus_wdata;

    // Bridge interface -> flat outputs
    assign bus_ready  = bus.ready;
    assign bus_rdata  = bus.rdata;
    assign bus_rvalid = bus.rvalid;

    // Pass the interface directly into the DUT
    aps6404l_3sqr_qspi_psram_controller dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .bus       (bus),      // Clean interface pass-through
        .sclk_en_o (sclk_en_o),
        .ce_n_o    (ce_n_o),
        .sio_i     (sio_i),
        .sio_o     (sio_o),
        .sio_oe_o  (sio_oe_o)
    );

endmodule

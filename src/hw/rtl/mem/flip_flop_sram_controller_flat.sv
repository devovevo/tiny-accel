module flip_flop_sram_controller_flat #(
    parameter integer ADDR_WIDTH = 32,
    parameter integer DATA_WIDTH = 32,
    parameter integer SEL_WIDTH = DATA_WIDTH/8,
    parameter integer MEM_SIZE = 1000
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
    output logic                  bus_stall
);

    // Instantiate SystemVerilog interface internally
    wishbone_if #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) bus ();

    // Bridge flat inputs -> interface
    assign bus.addr      = bus_addr;
    assign bus.sel       = bus_sel;
    assign bus.data_mosi = bus_data_mosi;
    assign bus.cyc       = bus_cyc;
    assign bus.stb       = bus_stb;
    assign bus.we        = bus_we;

    // Bridge interface outputs -> flat outputs
    assign bus_data_miso = bus.data_miso;
    assign bus_ack       = bus.ack;
    assign bus_err       = bus.err;
    assign bus_stall     = bus.stall;

    // Instantiate core controller
    flip_flop_sram_controller #(
        .DATA_WIDTH   (DATA_WIDTH),
        .MEM_SIZE     (MEM_SIZE)
    ) sram_core (
        .clk       (clk),
        .rst_n     (rst_n),
        .bus       (bus)
    );

endmodule

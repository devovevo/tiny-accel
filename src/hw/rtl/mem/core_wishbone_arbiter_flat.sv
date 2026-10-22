module core_wishbone_arbiter_flat #(
    parameter integer ADDR_WIDTH = 32,
    parameter integer DATA_WIDTH = 32,
    parameter integer SEL_WIDTH = DATA_WIDTH/8
)(
    input  logic                  clk,
    input  logic                  rst_n,

    // Flat Wishbone Target Ports (fetch)
    input  logic [ADDR_WIDTH-1:0] fetch_addr,
    input  logic [SEL_WIDTH-1:0]  fetch_sel,
    input  logic [DATA_WIDTH-1:0] fetch_data_mosi,
    input  logic                  fetch_cyc,
    input  logic                  fetch_stb,
    input  logic                  fetch_we,

    // Flat Wishbone Target Ports (mem)
    input  logic [ADDR_WIDTH-1:0] mem_addr,
    input  logic [SEL_WIDTH-1:0]  mem_sel,
    input  logic [DATA_WIDTH-1:0] mem_data_mosi,
    input  logic                  mem_cyc,
    input  logic                  mem_stb,
    input  logic                  mem_we,

    // Shared bus outputs
    output logic [DATA_WIDTH-1:0] bus_data_miso,
    output logic                  bus_ack,
    output logic                  bus_err,
    output logic                  bus_stall
);

    // Instantiate SystemVerilog interface internally
    wishbone_if #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) fetch ();

    wishbone_if #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) data ();

    wishbone_if #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) bus ();

    assign fetch.addr = fetch_addr;
    assign fetch.sel = fetch_sel;
    assign fetch.data_mosi = fetch_data_mosi;
    assign fetch.cyc = fetch_cyc;
    assign fetch.stb = fetch_stb;

    assign mem.addr = mem_addr;
    assign mem.sel = mem_sel;
    assign mem.mem_mosi = mem_data_mosi;
    assign mem.cyc = mem_cyc;
    assign mem.stb = mem_stb;
    assign mem.we = mem_we;

    assign bus_data_miso = buis.data_miso;
    assign bus_ack = bus.ack;
    assign bus_err = bus.err;
    assign bus_stall = bus.stall;

    core_wishbone_arbiter #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) arbiter (
        .clk(clk),
        .rst_n(rst_n),
        .fetch(fetch),
        .mem(mem),
        .bus(bus)
    );

endmodule;

module core_wishbone_arbiter_flat #(
    parameter integer ADDR_WIDTH = 32,
    parameter integer DATA_WIDTH = 32,
    parameter integer SEL_WIDTH = DATA_WIDTH/8
)(
    input  logic                  clk,
    input  logic                  rst_n,

    // Flat Wishbone Target Ports (code)
    input  logic [ADDR_WIDTH-1:0] code_addr,
    input  logic [SEL_WIDTH-1:0]  code_sel,
    input  logic [DATA_WIDTH-1:0] code_data_mosi,
    input  logic                  code_cyc,
    input  logic                  code_stb,
    input  logic                  code_we,

    // Flat Wishbone Target Ports (data)
    input  logic [ADDR_WIDTH-1:0] data_addr,
    input  logic [SEL_WIDTH-1:0]  data_sel,
    input  logic [DATA_WIDTH-1:0] data_data_mosi,
    input  logic                  data_cyc,
    input  logic                  data_stb,
    input  logic                  data_we,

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
    ) code ();





endmodule;

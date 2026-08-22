interface wishbone_if#(
    parameter integer DATA_WIDTH = 32,
    parameter integer ADDR_WIDTH = 32,
    parameter integer SEL_WIDTH = (DATA_WIDTH/8)
)();
    logic [ADDR_WIDTH-1:0] addr;
    logic [SEL_WIDTH-1:0] sel;
    logic [DATA_WIDTH-1:0] dat_mosi;
    logic [DATA_WIDTH-1:0] dat_miso;
    logic cyc;
    logic stb;
    logic we;
    logic ack;
    logic err;

    modport master (
        output cyc, stb, addr, sel, we, data_mosi,
        input ack, err, data_miso
    );

    modport slave (
        input adr, sel, data_mosi, cyc, stb, we,
        output ack, err, data_miso
    );
endinterface

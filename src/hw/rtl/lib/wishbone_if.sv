interface wishbone_if #(
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 32,
    parameter int SEL_WIDTH  = (DATA_WIDTH / 8)
)();
    logic [ADDR_WIDTH-1:0] addr;
    logic [SEL_WIDTH-1:0]  sel;
    logic [DATA_WIDTH-1:0] dat_mosi;
    logic [DATA_WIDTH-1:0] dat_miso;
    logic                  cyc;
    logic                  stb;
    logic                  we;
    logic                  ack;
    logic                  err;

    modport master (
        output cyc, stb, addr, sel, we, dat_mosi,
        input  ack, err, dat_miso
    );

    modport slave (
        input  cyc, stb, addr, sel, we, dat_mosi,
        output ack, err, dat_miso
    );
endinterface

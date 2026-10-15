interface wishbone_if #(
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 32,
    parameter int SEL_WIDTH  = (DATA_WIDTH / 8)
)();
    logic [ADDR_WIDTH-1:0] addr;
    logic [SEL_WIDTH-1:0]  sel;
    logic [DATA_WIDTH-1:0] data_mosi;
    logic [DATA_WIDTH-1:0] data_miso;
    logic                  cyc;
    logic                  stb;
    logic                  we;
    logic                  stall;
    logic                  ack;
    logic                  err;

    modport master (
        output cyc, stb, addr, sel, we, data_mosi,
        input  stall, ack, err, data_miso
    );

    modport slave (
        input  cyc, stb, addr, sel, we, data_mosi,
        output stall, ack, err, data_miso
    );
endinterface

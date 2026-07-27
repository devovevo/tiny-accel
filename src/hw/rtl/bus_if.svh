`ifndef BUS_IF_SVH
`define BUS_IF_SVH

interface bus_if #(
    parameter int DATA_WIDTH = 8,
    parameter int ADDR_WIDTH = 24
)();
    logic valid;
    logic we;
    logic [ADDR_WIDTH-1:0] addr;
    logic [DATA_WIDTH-1:0] wdata;
    logic ready;
    logic [DATA_WIDTH-1:0] rdata;
    logic rvalid;

    modport host(
        output valid, we, addr, wdata,
        input ready, rdata, rvalid
    );

    modport target(
        input valid, we, addr, wdata,
        output ready, rdata, rvalid
    );

endinterface;

`endif

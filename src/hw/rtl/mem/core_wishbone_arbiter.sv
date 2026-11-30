module core_wishbone_arbiter#(
    parameter int ADDR_WIDTH = 32,
    parameter int DATA_WIDTH = 32,
    parameter int SEL_WIDTH  = (DATA_WIDTH / 8)
)(
    input logic clk,
    input logic rst_n,

    wishbone_if.slave ibus,
    wishbone_if.slave dbus,

    wishbone_if.master bus
);
    logic src_mem_q, src_mem_d;
    logic cyc;

    assign cyc = src_mem_q ? dbus.cyc : ibus.cyc;
    assign src_mem_d = cyc ? src_mem_q : dbus.cyc;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            src_mem_q <= 1'b0;
        end else begin
            src_mem_q <= src_mem_d;
        end
    end

    assign bus.cyc = cyc;
    assign bus.stb = src_mem_q ? dbus.stb : ibus.stb;
    assign bus.addr = src_mem_q ? dbus.addr : ibus.addr;
    assign bus.sel = src_mem_q ? dbus.sel : ibus.sel;
    assign bus.we = src_mem_q ? dbus.we : ibus.we;
    assign bus.data_mosi = src_mem_q ? dbus.data_mosi : ibus.data_mosi;

    always_comb begin
        ibus.stall = 1'b1;
        ibus.ack = 1'b0;
        ibus.err = 1'b0;
        ibus.data_miso = bus.data_miso;

        dbus.stall = 1'b1;
        dbus.ack = 1'b0;
        dbus.err = 1'b0;
        dbus.data_miso = bus.data_miso;

        if (src_mem_q) begin
            dbus.stall = bus.stall;
            dbus.ack = bus.ack;
            dbus.err = bus.err;
        end else begin
            ibus.stall = bus.stall;
            ibus.ack = bus.ack;
            ibus.err = bus.err;
        end
    end

endmodule;

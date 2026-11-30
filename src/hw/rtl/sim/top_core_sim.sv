module top_core_sim #(
    parameter logic [31:0] RESET_VEC = 32'h0000_0000,
    parameter integer DATA_WIDTH = 32,
    parameter integer ADDR_WIDTH = 32,
    parameter integer MEM_SIZE = 2000
)(
    input logic clk,
    input logic rst_n
);

    wishbone_if ibus ();
    wishbone_if dbus ();
    wishbone_if bus ();

    flip_flop_sram_controller #(
        .DATA_WIDTH(DATA_WIDTH),
        .MEM_SIZE(MEM_SIZE)
    ) sram (
        .clk(clk),
        .rst_n(rst_n),
        .bus(bus)
    );

    core_wishbone_arbiter #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) arbiter (
        .clk(clk),
        .rst_n(rst_n),
        .ibus(ibus),
        .dbus(dbus),
        .bus(bus)
    );

    core #(
        .RESET_VEC(RESET_VEC)
    ) c (
        .clk(clk),
        .rst_n(rst_n),
        .ibus(ibus),
        .dbus(dbus)
    );

endmodule;


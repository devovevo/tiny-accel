module top_fetch_sim #(
    parameter logic [31:0] RESET_VEC = 32'h0000_0000,
    parameter integer DATA_WIDTH = 32,
    parameter integer MEM_SIZE = 2000
)(
    input logic clk,
    input logic rst_n,

    input logic branch_taken,
    input logic [31:0] branch_target,

    input logic stall_in,

    output logic [31:0] instr_out,
    output logic [31:0] pc_out,
    output logic instr_valid_out
);

    wishbone_if ibus ();
    flip_flop_sram_controller #(
        .DATA_WIDTH(DATA_WIDTH),
        .MEM_SIZE(MEM_SIZE)
    ) sram (
        .clk(clk),
        .rst_n(rst_n),
        .bus(ibus)
    );

    fetch #(
        .RESET_VEC(RESET_VEC)
    ) f (
        .clk(clk),
        .rst_n(rst_n),
        .ibus(ibus),
        .branch_taken(branch_taken),
        .branch_target(branch_target),
        .stall_in(stall_in),
        .instr_out(instr_out),
        .pc_out(pc_out),
        .instr_valid_out(instr_valid_out)
    );

endmodule;

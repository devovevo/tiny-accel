module fetch#(
    parameter integer INSTR_WIDTH = 16,
    parameter integer ADDR_WIDTH = 16,
    parameter logic [ADDR_WIDTH-1:0] RESET_VEC
)(
    input logic clk,
    input logic rst_n,

    wishbone_if.host bus,

    input logic [ADDR_WIDTH-1:0] pc_in,
    output logic [INSTR_WIDTH-1:0] instr_out,
    output logic instr_valid_out
);
    logic [ADDR_WIDTH-1:0] pc_q, pc_d;

    always_ff begin
        if (!rst_n) begin
            pc_q <= RESET_VEC;
        end else begin
            pc_q <= pc_d;
        end
    end
endmodule;

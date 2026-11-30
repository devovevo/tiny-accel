module top_memory_sim #(
    parameter integer DATA_WIDTH = 32,
    parameter integer MEM_SIZE = 1000
)(
    input  logic                   clk,
    input  logic                   rst_n,

    // Pipeline Inputs (Slimmed Control Payload)
    input  pipeline_pkg::mem_op_e  mem_op,
    input  logic                   is_bubble,

    input  logic [31:0]            alu_result_in,
    input  logic [31:0]            store_data_in,

    // Outputs
    output logic [31:0]            mem_result_out,
    output logic                   stall_out
);
    wishbone_if bus ();
    flip_flop_sram_controller #(
        .DATA_WIDTH(DATA_WIDTH),
        .MEM_SIZE(MEM_SIZE)
    ) sram (
        .clk(clk),
        .rst_n(rst_n),
        .bus(bus)
    );

    pipeline_pkg::ex_mem_ctrl_t ctrl_in;
    assign ctrl_in.rd = 3'b0;
    assign ctrl_in.mem_op = mem_op;
    assign ctrl_in.wb_arg = pipeline_pkg::WB_NONE;
    assign ctrl_in.wb_we = 1'b0;
    assign ctrl_in.is_bubble = is_bubble;

    memory mem (
        .clk(clk),
        .rst_n(rst_n),
        .dbus(bus),
        .ctrl_in(ctrl_in),
        .alu_result_in(alu_result_in),
        .store_data_in(store_data_in),
        .mem_result_out(mem_result_out),
        .stall_out(stall_out)
    );

endmodule;

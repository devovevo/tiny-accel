// ==============================================================================
// Writeback Stage: Drives Register File write enable, address, and data
// based on slimmed mem_wb_ctrl_t.
// ==============================================================================
import pipeline_pkg::*;

module writeback (
    input  pipeline_pkg::mem_wb_ctrl_t ctrl_in,
    input  logic [31:0]                result_in,

    output logic                       rf_we,
    output logic [2:0]                 rf_rd_addr,
    output logic [31:0]                rf_rd_data
);

    assign rf_we      = !ctrl_in.is_bubble && ctrl_in.wb_we && (ctrl_in.rd != 3'b000);
    assign rf_rd_addr = ctrl_in.rd;
    assign rf_rd_data = result_in;

endmodule

// ==============================================================================
// Forwarding Unit: Resolves RAW data hazards across EX, MEM, and WB stages
// ==============================================================================
module forwarding_unit (
    input  logic [2:0] ex_rs1,
    input  logic [2:0] ex_rs2,
    input  logic       ex_rs1_used,
    input  logic       ex_rs2_used,

    input  logic [2:0] mem_rd,
    input  logic       mem_wb_we,

    input  logic [2:0] wb_rd,
    input  logic       wb_wb_we,

    output logic [1:0] fwd_rs1_sel, // 2'b00: RegFile, 2'b01: from MEM, 2'b10: from WB
    output logic [1:0] fwd_rs2_sel
);

    // RS1 Forwarding Priority: MEM stage has newer data than WB stage
    always_comb begin
        fwd_rs1_sel = 2'b00;
        if (ex_rs1_used && (ex_rs1 != 3'b000)) begin
            if (mem_wb_we && (mem_rd == ex_rs1)) begin
                fwd_rs1_sel = 2'b01; // Forward from MEM
            end else if (wb_wb_we && (wb_rd == ex_rs1)) begin
                fwd_rs1_sel = 2'b10; // Forward from WB
            end
        end
    end

    // RS2 Forwarding Priority
    always_comb begin
        fwd_rs2_sel = 2'b00;
        if (ex_rs2_used && (ex_rs2 != 3'b000)) begin
            if (mem_wb_we && (mem_rd == ex_rs2)) begin
                fwd_rs2_sel = 2'b01; // Forward from MEM
            end else if (wb_wb_we && (wb_rd == ex_rs2)) begin
                fwd_rs2_sel = 2'b10; // Forward from WB
            end
        end
    end

endmodule

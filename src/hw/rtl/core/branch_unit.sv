// ==============================================================================
// Branch Unit: Evaluates branch conditions and calculates target addresses
// ==============================================================================
import pipeline_pkg::*;

module branch_unit (
    input  pipeline_pkg::branch_op_e branch_op,
    input  logic [31:0]              pc_in,
    input  logic [31:0]              imm_in,
    input  logic [31:0]              rs1_in,
    input  logic                     alu_zero,
    input  logic                     alu_carry,
    input  logic                     alu_ovf,
    input  logic                     alu_sign,

    output logic                     branch_taken,
    output logic [31:0]              branch_target
);

    logic cond_met;
    logic is_slt;
    logic is_sltu;

    assign is_slt  = alu_sign ^ alu_ovf;
    assign is_sltu = ~alu_carry;

    always_comb begin
        case (branch_op)
            pipeline_pkg::BR_JAL, pipeline_pkg::BR_JALR: cond_met = 1'b1;
            pipeline_pkg::BR_BEQ:                        cond_met = alu_zero;
            pipeline_pkg::BR_BNE:                        cond_met = ~alu_zero;
            pipeline_pkg::BR_BLT:                        cond_met = is_slt;
            pipeline_pkg::BR_BGE:                        cond_met = ~is_slt;
            pipeline_pkg::BR_BLTU:                       cond_met = is_sltu;
            pipeline_pkg::BR_BGEU:                       cond_met = ~is_sltu;
            default:                                     cond_met = 1'b0;
        endcase
    end

    assign branch_taken  = cond_met && (branch_op != pipeline_pkg::BR_NONE);
    // JALR target is (rs1 + imm) & ~1; JAL/Branch target is pc + imm
    assign branch_target = (branch_op == pipeline_pkg::BR_JALR) ? ((rs1_in + imm_in) & ~32'd1) : (pc_in + imm_in);

endmodule

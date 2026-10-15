// ==============================================================================
// Branch Unit: Evaluates branch conditions and calculates target addresses
// ==============================================================================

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

    logic is_slt;
    logic is_sltu;

    assign is_slt  = alu_sign ^ alu_ovf;
    assign is_sltu = ~alu_carry;

    always_comb begin
        case (branch_op)
            pipeline_pkg::BR_JAL, pipeline_pkg::BR_JALR: branch_taken = 1'b1;
            pipeline_pkg::BR_BEQ:                        branch_taken = alu_zero;
            pipeline_pkg::BR_BNE:                        branch_taken = ~alu_zero;
            pipeline_pkg::BR_BLT:                        branch_taken = is_slt;
            pipeline_pkg::BR_BGE:                        branch_taken = ~is_slt;
            pipeline_pkg::BR_BLTU:                       branch_taken = is_sltu;
            pipeline_pkg::BR_BGEU:                       branch_taken = ~is_sltu;
            default:                                     branch_taken = 1'b0;
        endcase
    end

    // Shared target adder: choose base (rs1 vs pc) before adding imm
    logic [31:0] base_addr;
    logic [31:0] target_raw;

    assign base_addr  = (branch_op == pipeline_pkg::BR_JALR) ? rs1_in : pc_in;
    assign target_raw = base_addr + imm_in;

    // Mask bit 0 specifically for JALR alignment requirements
    assign branch_target = (branch_op == pipeline_pkg::BR_JALR) ?
        {target_raw[31:1], 1'b0} : target_raw;

endmodule

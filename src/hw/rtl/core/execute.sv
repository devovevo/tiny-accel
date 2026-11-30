// ==============================================================================
// Execute Stage: Pure Datapath
// Multiplexes operands using pre-decoded control signals, invokes ALU and Branch Unit.
// ==============================================================================

module execute (
    input  pipeline_pkg::instruction_t instr_in,
    input  logic [31:0]                pc_in,

    // Register File / Forwarding Inputs
    input  logic [31:0]                rs1_data_rf,
    input  logic [31:0]                rs2_data_rf,
    input  logic [31:0]                mem_fwd_data,
    input  logic [31:0]                wb_fwd_data,
    input  pipeline_pkg::fwd_sel_e     fwd_rs1_sel,
    input  pipeline_pkg::fwd_sel_e     fwd_rs2_sel,

    // Outputs
    output logic [31:0]                alu_result_out,
    output logic [31:0]                store_data_out,
    output logic                       branch_taken_out,
    output logic [31:0]                branch_target_out
);

    // 1. Resolve Forwarded RS1 and RS2 values
    logic [31:0] rs1_fwd;
    logic [31:0] rs2_fwd;

    always_comb begin
        unique case (fwd_rs1_sel)
            pipeline_pkg::FWD_REG: rs1_fwd = rs1_data_rf;
            pipeline_pkg::FWD_MEM: rs1_fwd = mem_fwd_data;
            pipeline_pkg::FWD_WB: rs1_fwd = wb_fwd_data;
        endcase
    end

    always_comb begin
        unique case (fwd_rs2_sel)
            pipeline_pkg::FWD_REG: rs2_fwd = rs2_data_rf;
            pipeline_pkg::FWD_MEM: rs2_fwd = mem_fwd_data;
            pipeline_pkg::FWD_WB: rs2_fwd = wb_fwd_data;
        endcase
    end

    // Store data is always the forwarded RS2
    assign store_data_out = rs2_fwd;

    // 2. Select ALU Operands based on pre-decoded controls (Zero late decoding!)
    logic [31:0] op_a;
    logic [31:0] op_b;

    always_comb begin
        case (instr_in.alu_rs1_arg)
            pipeline_pkg::ALU_RS1_RS1:  op_a = rs1_fwd;
            pipeline_pkg::ALU_RS1_PC:   op_a = pc_in;
            pipeline_pkg::ALU_RS1_ZERO: op_a = 32'b0;
            default:                   op_a = rs1_fwd;
        endcase
    end

    always_comb begin
        case (instr_in.alu_rs2_arg)
            pipeline_pkg::ALU_RS2_RS2:    op_b = rs2_fwd;
            pipeline_pkg::ALU_RS2_IMM:    op_b = instr_in.imm;
            pipeline_pkg::ALU_RS2_CONST4: op_b = 32'd4;
            default:                     op_b = rs2_fwd;
        endcase
    end

    // 3. Main ALU
    logic alu_zero, alu_carry, alu_ovf;
    logic [31:0] alu_raw;

    alu u_alu (
        .op_a       (op_a),
        .op_b       (op_b),
        .alu_op     (instr_in.alu_op),
        .result     (alu_raw),
        .zero_flag  (alu_zero),
        .carry_flag (alu_carry),
        .ovf_flag   (alu_ovf)
    );

    assign alu_result_out = alu_raw;

    // 4. Branch Evaluation Unit
    branch_unit u_branch (
        .branch_op     (instr_in.branch_op),
        .pc_in         (pc_in),
        .imm_in        (instr_in.imm),
        .rs1_in        (rs1_fwd),
        .alu_zero      (alu_zero),
        .alu_carry     (alu_carry),
        .alu_ovf       (alu_ovf),
        .alu_sign      (alu_raw[31]),
        .branch_taken  (branch_taken_out),
        .branch_target (branch_target_out)
    );

endmodule

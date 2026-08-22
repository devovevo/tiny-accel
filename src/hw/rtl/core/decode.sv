// ==============================================================================
// Decode Stage: Instruction decoding and micro-operation generation
// ==============================================================================
import rv32e_pkg::*;
import pipeline_pkg::*;

module decode (
    input  logic                          instr_valid_in,
    input  logic [31:0]                   instr_in,

    output pipeline_pkg::instruction_t   instr_out
);

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;
    logic [2:0] rd_raw;
    logic [2:0] rs1_raw;
    logic [2:0] rs2_raw;

    assign opcode  = instr_in[6:0];
    assign funct3  = instr_in[14:12];
    assign funct7  = instr_in[31:25];
    // 3-bit register address (x0 - x7)
    assign rd_raw  = instr_in[9:7];
    assign rs1_raw = instr_in[17:15];
    assign rs2_raw = instr_in[22:20];

    // Immediates
    logic [31:0] imm_i, imm_s, imm_b, imm_u, imm_j;
    assign imm_i = {{20{instr_in[31]}}, instr_in[31:20]};
    assign imm_s = {{20{instr_in[31]}}, instr_in[31:25], instr_in[11:7]};
    assign imm_b = {{19{instr_in[31]}}, instr_in[31], instr_in[7], instr_in[30:25], instr_in[11:8], 1'b0};
    assign imm_u = {instr_in[31:12], 12'b0};
    assign imm_j = {{11{instr_in[31]}}, instr_in[31], instr_in[19:12], instr_in[20], instr_in[30:21], 1'b0};

    always_comb begin
        instr_out = pipeline_pkg::NOP;

        if (instr_valid_in) begin
            instr_out.is_bubble = 1'b0;
            instr_out.rd        = rd_raw;
            instr_out.rs1       = rs1_raw;
            instr_out.rs2       = rs2_raw;

            casez (opcode)
                // LUI
                7'b0110111: begin
                    instr_out.imm         = imm_u;
                    instr_out.alu_op      = pipeline_pkg::ALU_PASS_B;
                    instr_out.alu_rs1_arg = pipeline_pkg::ALU_RS1_ZERO;
                    instr_out.alu_rs2_arg = pipeline_pkg::ALU_RS2_IMM;
                    instr_out.wb_arg      = pipeline_pkg::WB_ALU;
                    instr_out.wb_we       = 1'b1;
                end

                // AUIPC
                7'b0010111: begin
                    instr_out.imm         = imm_u;
                    instr_out.alu_op      = pipeline_pkg::ALU_ADD;
                    instr_out.alu_rs1_arg = pipeline_pkg::ALU_RS1_PC;
                    instr_out.alu_rs2_arg = pipeline_pkg::ALU_RS2_IMM;
                    instr_out.wb_arg      = pipeline_pkg::WB_ALU;
                    instr_out.wb_we       = 1'b1;
                end

                // JAL
                7'b1101111: begin
                    instr_out.imm         = imm_j;
                    instr_out.branch_op   = pipeline_pkg::BR_JAL;
                    instr_out.alu_op      = pipeline_pkg::ALU_ADD;
                    instr_out.alu_rs1_arg = pipeline_pkg::ALU_RS1_PC;
                    instr_out.alu_rs2_arg = pipeline_pkg::ALU_RS2_CONST4; // Link: PC + 4
                    instr_out.wb_arg      = pipeline_pkg::WB_ALU;
                    instr_out.wb_we       = 1'b1;
                end

                // JALR
                7'b1100111: begin
                    instr_out.imm         = imm_i;
                    instr_out.rs1_used    = 1'b1;
                    instr_out.branch_op   = pipeline_pkg::BR_JALR;
                    instr_out.alu_op      = pipeline_pkg::ALU_ADD;
                    instr_out.alu_rs1_arg = pipeline_pkg::ALU_RS1_PC;
                    instr_out.alu_rs2_arg = pipeline_pkg::ALU_RS2_CONST4; // Link: PC + 4
                    instr_out.wb_arg      = pipeline_pkg::WB_ALU;
                    instr_out.wb_we       = 1'b1;
                end

                // Branches
                7'b1100011: begin
                    instr_out.imm         = imm_b;
                    instr_out.rs1_used    = 1'b1;
                    instr_out.rs2_used    = 1'b1;
                    instr_out.alu_op      = pipeline_pkg::ALU_SUB; // For comparison flags
                    instr_out.alu_rs1_arg = pipeline_pkg::ALU_RS1_RS1;
                    instr_out.alu_rs2_arg = pipeline_pkg::ALU_RS2_RS2;
                    case (funct3)
                        3'b000:  instr_out.branch_op = pipeline_pkg::BR_BEQ;
                        3'b001:  instr_out.branch_op = pipeline_pkg::BR_BNE;
                        3'b100:  instr_out.branch_op = pipeline_pkg::BR_BLT;
                        3'b101:  instr_out.branch_op = pipeline_pkg::BR_BGE;
                        3'b110:  instr_out.branch_op = pipeline_pkg::BR_BLTU;
                        3'b111:  instr_out.branch_op = pipeline_pkg::BR_BGEU;
                        default: instr_out.branch_op = pipeline_pkg::BR_NONE;
                    endcase
                end

                // Loads
                7'b0000011: begin
                    instr_out.imm         = imm_i;
                    instr_out.rs1_used    = 1'b1;
                    instr_out.alu_op      = pipeline_pkg::ALU_ADD;
                    instr_out.alu_rs1_arg = pipeline_pkg::ALU_RS1_RS1;
                    instr_out.alu_rs2_arg = pipeline_pkg::ALU_RS2_IMM;
                    instr_out.wb_arg      = pipeline_pkg::WB_MEM;
                    instr_out.wb_we       = 1'b1;
                    case (funct3)
                        3'b000:  instr_out.mem_op = pipeline_pkg::MEM_OP_LB;
                        3'b001:  instr_out.mem_op = pipeline_pkg::MEM_OP_LH;
                        3'b010:  instr_out.mem_op = pipeline_pkg::MEM_OP_LW;
                        3'b100:  instr_out.mem_op = pipeline_pkg::MEM_OP_LBU;
                        3'b101:  instr_out.mem_op = pipeline_pkg::MEM_OP_LHU;
                        default: instr_out.mem_op = pipeline_pkg::MEM_OP_NOP;
                    endcase
                end

                // Stores
                7'b0100011: begin
                    instr_out.imm         = imm_s;
                    instr_out.rs1_used    = 1'b1;
                    instr_out.rs2_used    = 1'b1;
                    instr_out.alu_op      = pipeline_pkg::ALU_ADD;
                    instr_out.alu_rs1_arg = pipeline_pkg::ALU_RS1_RS1;
                    instr_out.alu_rs2_arg = pipeline_pkg::ALU_RS2_IMM;
                    case (funct3)
                        3'b000:  instr_out.mem_op = pipeline_pkg::MEM_OP_SB;
                        3'b001:  instr_out.mem_op = pipeline_pkg::MEM_OP_SH;
                        3'b010:  instr_out.mem_op = pipeline_pkg::MEM_OP_SW;
                        default: instr_out.mem_op = pipeline_pkg::MEM_OP_NOP;
                    endcase
                end

                // OP-IMM
                7'b0010011: begin
                    instr_out.imm         = imm_i;
                    instr_out.rs1_used    = 1'b1;
                    instr_out.alu_rs1_arg = pipeline_pkg::ALU_RS1_RS1;
                    instr_out.alu_rs2_arg = pipeline_pkg::ALU_RS2_IMM;
                    instr_out.wb_arg      = pipeline_pkg::WB_ALU;
                    instr_out.wb_we       = 1'b1;
                    case (funct3)
                        3'b000:  instr_out.alu_op = pipeline_pkg::ALU_ADD;
                        3'b001:  instr_out.alu_op = pipeline_pkg::ALU_SLL;
                        3'b010:  instr_out.alu_op = pipeline_pkg::ALU_SLT;
                        3'b011:  instr_out.alu_op = pipeline_pkg::ALU_SLTU;
                        3'b100:  instr_out.alu_op = pipeline_pkg::ALU_XOR;
                        3'b101:  instr_out.alu_op = funct7[5] ? pipeline_pkg::ALU_SRA : pipeline_pkg::ALU_SRL;
                        3'b110:  instr_out.alu_op = pipeline_pkg::ALU_OR;
                        3'b111:  instr_out.alu_op = pipeline_pkg::ALU_AND;
                        default: instr_out.alu_op = pipeline_pkg::ALU_ADD;
                    endcase
                end

                // OP
                7'b0110011: begin
                    instr_out.rs1_used    = 1'b1;
                    instr_out.rs2_used    = 1'b1;
                    instr_out.alu_rs1_arg = pipeline_pkg::ALU_RS1_RS1;
                    instr_out.alu_rs2_arg = pipeline_pkg::ALU_RS2_RS2;
                    instr_out.wb_arg      = pipeline_pkg::WB_ALU;
                    instr_out.wb_we       = 1'b1;
                    case (funct3)
                        3'b000:  instr_out.alu_op = funct7[5] ? pipeline_pkg::ALU_SUB : pipeline_pkg::ALU_ADD;
                        3'b001:  instr_out.alu_op = pipeline_pkg::ALU_SLL;
                        3'b010:  instr_out.alu_op = pipeline_pkg::ALU_SLT;
                        3'b011:  instr_out.alu_op = pipeline_pkg::ALU_SLTU;
                        3'b100:  instr_out.alu_op = pipeline_pkg::ALU_XOR;
                        3'b101:  instr_out.alu_op = funct7[5] ? pipeline_pkg::ALU_SRA : pipeline_pkg::ALU_SRL;
                        3'b110:  instr_out.alu_op = pipeline_pkg::ALU_OR;
                        3'b111:  instr_out.alu_op = pipeline_pkg::ALU_AND;
                        default: instr_out.alu_op = pipeline_pkg::ALU_ADD;
                    endcase
                end

                default: begin
                    instr_out = pipeline_pkg::NOP;
                end
            endcase
        end
    end

endmodule

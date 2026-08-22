module decode#(
    parameter integer INSTR_WIDTH = 32,
    parameter integer ADDR_WIDTH = 32
)(
    input logic clk,
    input logic rst_n,

    input logic [INSTR_WIDTH-1:0] instr_in,
    input logic [ADDR_WIDTH-1:0] pc_in,

    output rv32c::instruction_t instr_out
);
    rv32c::instruction_t instr_q, instr_d;
    assign instr_out = instr_q;

    op_e decoded_op;

    logic [6:0] op      = instr_in[6:0];
    logic [2:0] funct3  = instr_in[14:12];
    logic [6:0] funct7  = instr_in[31:25];
    logic alt_func      = funct7[5];
    logic funct1        = instr_in[20];

    always_comb begin
        casez (op)
            // Normal arithmetic functions
            7'b0110011: begin
                case (funct3)
                    3'b000:
                        decoded_op = alt_func ? OP_SUB : OP_ADD;
                    3'b111:
                        decoded_op = OP_AND;
                    3'b110:
                        decoded_op = OP_OR;
                    3'b100:
                        decoded_op = OP_XOR;
                    3'b001:
                        decoded_op = OP_SLL;
                    3'b101:
                        decoded_op = alt_func ? OP_SRA : OP_SRL;
                    3'b010:
                        decoded_op = OP_SLT;
                    3'b011:
                        decoded_op = OP_SLTU;
                    default:
                        ;
                endcase
            end
            // Imm arithmetic functions
            7'b0010011: begin
                case (funct3)
                    3'b000:
                        decoded_op = OP_ADDI;
                    3'b111:
                        decoded_op = OP_ANDI;
                    3'b110:
                        decoded_op = OP_ORI;
                    3'b100:
                        decoded_op = OP_XORI;
                    3'b001:
                        decoded_op = OP_SLLI;
                    3'b101:
                        decoded_op = alt_func ? OP_SRAI : OP_SRLI;
                    3'b010:
                        decoded_op = OP_SLTI;
                    3'b011:
                        decoded_op = OP_SLTIU;
                    default:
                        ;
                endcase
            end
            // Load
            7'b0000011: begin
                case (funct3)
                    3'b000:
                        decoded_op = OP_LB;
                    3'b100:
                        decoded_op = OP_LBU;
                    3'b001:
                        decoded_op = OP_LH;
                    3'b101:
                        decoded_op = OP_LHU;
                    3'b010:
                        decoded_op = OP_LW;
                    default:
                        ;
                endcase
            end
            // Store
            7'b0100011: begin
                case (funct3)
                    3'b000:
                        decoded_op = OP_SB;
                    3'b001:
                        decoded_op = OP_SH;
                    3'b010:
                        decoded_op = OP_SW;
                    default:
                        ;
                endcase
            end
            // Branch
            7'b1100011: begin
                case (funct3)
                    3'b000:
                        decoded_op = OP_BEQ;
                    3'b001:
                        decoded_op = OP_BNE;
                    3'b100:
                        decoded_op = OP_BLT;
                    3'b110:
                        decoded_op = OP_BLTU;
                    3'b101:
                        decoded_op = OP_BGE;
                    3'b111:
                        decoded_op = OP_BGEU;
                    default:
                        ;
                endcase
            end
            // Jump
            7'b1101111:
                decoded_op = OP_JAL;
            7'b1100111:
                decoded_op = OP_JALR;
            // Misc
            7'b0010111:
                decoded_op = OP_AUIPC;
            7'b0110111:
                decoded_op = OP_LUI;
            // Environment
            7'b1110011:
                decoded_op = funct1 ? OP_EBREAK : OP_ECALL;
            default:
                ;
        endcase
    end

    always_comb begin
        instr_d.rd  = instr_in[11:7];
        instr_d.rs1 = instr_in[19:15];
        instr_d.rs2 = instr_in[24:20];

        instr_d.alu_op = ADD;
        instr_d.rs1_arg = ARG_RS1;
        instr_d.rs2_arg = ARG_RS2;

        instr_d.mem_op = MEM_NOP;
        instr_d.wb_arg = WB_PIPE;

        case (decoded_op)
            OP_ADD:
                // We set this automatically
            OP_SUB:
                instr_d.alu_op = ALU_SUB;
            OP_AND:
                instr_d.alu_op = ALU_AND;
            OP_OR:
                instr_d.alu_op = ALU_OR;
            OP_XOR:
                instr_d.alu_op = ALU_XOR;
            OP_SLL:
                instr_d.alu_op = ALU_SLL;
            OP_SRL:
                instr_d.alu_op = ALU_SRL;
            OP_SRA:
                instr_d.alu_op = ALU_SRA;
            OP_SLT:
                instr_d.alu_op = ALU_SLT;
            OP_SLTU:
                instr_d.alu_op = ALU_SLTU;
            default:
                ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            instr_q <= rv32c::NOP;
        end else begin
            instr_q <= instr_d;
        end
    end
endmodule

package alu_pkg;
    typedef enum logic [3:0] {
        ALU_ADD,
        ALU_SUB,
        ALU_AND,
        ALU_OR,
        ALU_XOR,
        ALU_SLL,
        ALU_SRL,
        ALU_SRA,
        ALU_SLT,
        ALU_SLTU,
        ALU_PASS_B
    } alu_op_e;

    typedef enum logic [1:0] {
        ALU_RS1_RS1,
        ALU_RS1_PC,
        ALU_RS1_ZERO
    } alu_rs1_arg_e;

    typedef enum logic [1:0] {
        ALU_RS2_RS2,
        ALU_RS2_IMM,
        ALU_RS2_CONST4
    } alu_rs2_arg_e;

    typedef enum logic [3:0] {
        BR_NONE,
        BR_JAL,
        BR_JALR,
        BR_BEQ,
        BR_BNE,
        BR_BLT,
        BR_BGE,
        BR_BLTU,
        BR_BGEU
    } branch_op_e;
endpackage

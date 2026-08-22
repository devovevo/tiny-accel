package alu;
    typedef enum logic [2:0] {
        ALU_ADD,
        ALU_SUB,
        ALU_AND,
        ALU_XOR,
        ALU_OR,
        ALU_SLL,
        ALU_SRL,
        ALU_SRA,
        ALU_SLT,
        ALU_SLTU
    } alu_op_e;

    typedef enum logic [1:0] {
        ALU_RS1_RS1,
        ALU_RS1_PC
    } alu_rs1_arg_e;

    typedef enum logic [2:0] {
        ALU_RS2_RS2,
        ALU_RS2_IMM
    } alu_rs2_arg_e;
endpackage;

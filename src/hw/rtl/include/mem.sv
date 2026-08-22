package mem_pkg;
    typedef enum logic [3:0] {
        MEM_OP_LB,
        MEM_OP_LBU,
        MEM_OP_LH,
        MEM_OP_LHU,
        MEM_OP_LW,
        MEM_OP_SB,
        MEM_OP_SH,
        MEM_OP_SW,
        MEM_OP_NOP
    } mem_op_e;
endpackage

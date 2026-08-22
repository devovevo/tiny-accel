package decode;
    typedef struct packed {
        logic [2:0] rd;
        logic [2:0] rs1;
        logic [2:0] rs2;

        // Immediate already sign extended in decode
        logic [31:0] imm;

        alu_op_e alu_op;

        alu_rs1_arg_e alu_rs1_arg;
        alu_rs2_arg_e alu_rs2_arg;

        mem_op_e mem_op;

        wb_arg_e wb_arg;
        logic wb_n, wb_z, wb_p;
    } instruction_t;

    localparam instruction_t NOP = '{
        op: op::ADD,
        rd: 3'b0,
        rs1: 3'b0,
        rs2: 3'b0,
        imm: 16'b0
    };
endpackage;

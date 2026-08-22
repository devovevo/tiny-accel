import alu_pkg::*;
import mem_pkg::*;
import writeback_pkg::*;

package decode_pkg;

    typedef struct packed {
        logic [2:0]     rd;
        logic [2:0]     rs1;
        logic [2:0]     rs2;
        logic           rs1_used;
        logic           rs2_used;

        // Immediate sign-extended in decode
        logic [31:0]    imm;

        alu_op_e        alu_op;
        alu_rs1_arg_e   alu_rs1_arg;
        alu_rs2_arg_e   alu_rs2_arg;
        branch_op_e     branch_op;

        mem_op_e        mem_op;

        wb_arg_e        wb_arg;
        logic           wb_we;

        logic           is_bubble;
    } instruction_t;

    localparam instruction_t NOP = instruction_t'(1'b1);

endpackage

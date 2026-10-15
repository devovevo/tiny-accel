// ==============================================================================
// Pipeline Package: Centralized Microarchitectural Types and Control Bundles
// ==============================================================================
package pipeline_pkg;

    // ALU Operations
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

    // ALU Operand Mux Selectors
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

    // Branch Operations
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

    // Memory Access Operations
    typedef enum logic [3:0] {
        MEM_OP_NOP,
        MEM_OP_LB,
        MEM_OP_LBU,
        MEM_OP_LH,
        MEM_OP_LHU,
        MEM_OP_LW,
        MEM_OP_SB,
        MEM_OP_SH,
        MEM_OP_SW
    } mem_op_e /*verilator public*/;

    // Writeback Source
    typedef enum logic [1:0] {
        WB_ALU,
        WB_MEM,
        WB_NONE
    } wb_arg_e;

    // Forwarding Mux Select
    typedef enum logic [1:0] {
        FWD_REG,
        FWD_MEM,
        FWD_WB
    } fwd_sel_e;

    // Decoded Instruction Control Bundle (from Decode Stage)
    typedef struct packed {
        logic [2:0]     rd;
        logic [2:0]     rs1;
        logic [2:0]     rs2;
        logic           rs1_used;
        logic           rs2_used;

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

    // Slimmed EX/MEM Stage Control Payload
    typedef struct packed {
        logic [2:0]     rd;
        mem_op_e        mem_op;
        wb_arg_e        wb_arg;
        logic           wb_we;
        logic           is_bubble;
    } ex_mem_ctrl_t;

    localparam ex_mem_ctrl_t EX_MEM_NOP = ex_mem_ctrl_t'(1'b1);

    // Slimmed MEM/WB Stage Control Payload
    typedef struct packed {
        logic [2:0]     rd;
        logic           wb_we;
        logic           is_bubble;
    } mem_wb_ctrl_t;

    localparam mem_wb_ctrl_t MEM_WB_NOP = mem_wb_ctrl_t'(1'b1);

    // Forwarding Payload
    typedef struct packed {
        logic        data_valid;
        logic [31:0] data;
        logic [2:0]  addr;
    } forwarding_t;

    // Fetch Output Payload
    typedef struct packed {
        logic [31:0] instr;
        logic [31:0] pc;
        logic        instr_valid;
    } fetch_output_t;

endpackage

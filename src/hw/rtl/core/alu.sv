// ==============================================================================
// 32-bit Arithmetic Logic Unit
// Arithmetic, logic, unified area-optimized shifter, and comparison flags.
// ==============================================================================
import pipeline_pkg::*;

module alu (
    input  logic [31:0]          op_a,
    input  logic [31:0]          op_b,
    input  pipeline_pkg::alu_op_e alu_op,
    output logic [31:0]          result,
    output logic                 zero_flag,
    output logic                 carry_flag,
    output logic                 ovf_flag
);

    logic [32:0] adder_raw;
    logic        is_sub;
    logic [4:0]  shamt;

    assign is_sub = (alu_op == pipeline_pkg::ALU_SUB || alu_op == pipeline_pkg::ALU_SLT || alu_op == pipeline_pkg::ALU_SLTU);
    assign shamt  = op_b[4:0];

    // Single 33-bit Adder for both addition and subtraction
    assign adder_raw  = is_sub ? ({1'b0, op_a} - {1'b0, op_b}) : ({1'b0, op_a} + {1'b0, op_b});
    assign carry_flag = adder_raw[32];
    assign zero_flag  = (adder_raw[31:0] == 32'b0);
    assign ovf_flag   = (op_a[31] ^ op_b[31] ^ is_sub) & (op_a[31] ^ adder_raw[31]);

    logic slt_res;
    logic sltu_res;
    assign slt_res  = adder_raw[31] ^ ovf_flag;
    assign sltu_res = ~carry_flag;

    // --- Unified Area-Optimized Barrel Shifter ---
    // Reverses bit order for SLL so a single right-shifter handles SLL, SRL, and SRA.
    logic [31:0] shift_in;
    always_comb begin
        for (int i = 0; i < 32; i = i + 1) begin
            shift_in[i] = (alu_op == pipeline_pkg::ALU_SLL) ? op_a[31-i] : op_a[i];
        end
    end

    logic signed [32:0] shift_ext;
    assign shift_ext = {(alu_op == pipeline_pkg::ALU_SRA) ? shift_in[31] : 1'b0, shift_in};
    logic [31:0] shift_raw;
    assign shift_raw = shift_ext >>> shamt;

    logic [31:0] shift_out;
    always_comb begin
        for (int i = 0; i < 32; i = i + 1) begin
            shift_out[i] = (alu_op == pipeline_pkg::ALU_SLL) ? shift_raw[31-i] : shift_raw[i];
        end
    end

    always_comb begin
        case (alu_op)
            pipeline_pkg::ALU_ADD:    result = adder_raw[31:0];
            pipeline_pkg::ALU_SUB:    result = adder_raw[31:0];
            pipeline_pkg::ALU_AND:    result = op_a & op_b;
            pipeline_pkg::ALU_OR:     result = op_a | op_b;
            pipeline_pkg::ALU_XOR:    result = op_a ^ op_b;
            pipeline_pkg::ALU_SLL,
            pipeline_pkg::ALU_SRL,
            pipeline_pkg::ALU_SRA:    result = shift_out;
            pipeline_pkg::ALU_SLT:    result = {31'b0, slt_res};
            pipeline_pkg::ALU_SLTU:   result = {31'b0, sltu_res};
            pipeline_pkg::ALU_PASS_B: result = op_b;
            default:                  result = adder_raw[31:0];
        endcase
    end

endmodule

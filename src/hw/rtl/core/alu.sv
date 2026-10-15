// ==============================================================================
// 32-bit Arithmetic Logic Unit
// Optimized RISC-V compliant ALU execution block
// ==============================================================================

module alu
(
    input  logic [31:0]            op_a,
    input  logic [31:0]            op_b,
    input  pipeline_pkg::alu_op_e  alu_op,
    output logic [31:0]            result,
    output logic                   zero_flag,
    output logic                   carry_flag,
    output logic                   ovf_flag
);

    logic [31:0] b_mux;
    logic [32:0] adder_raw;
    logic        is_sub;
    logic [4:0]  shamt;
    logic [31:0] shift_res;

    assign is_sub = (alu_op == pipeline_pkg::ALU_SUB)  ||
                    (alu_op == pipeline_pkg::ALU_SLT)  ||
                    (alu_op == pipeline_pkg::ALU_SLTU);

    assign shamt  = op_b[4:0];

    // Shared Adder/Subtractor
    assign b_mux     = is_sub ? ~op_b : op_b;
    assign adder_raw = {1'b0, op_a} + {1'b0, b_mux} + {32'b0, is_sub};

    // Flags
    assign carry_flag = adder_raw[32];
    assign ovf_flag   = (op_a[31] == b_mux[31]) && (adder_raw[31] != op_a[31]);

    // Comparison evaluations
    logic slt_res;
    logic sltu_res;

    assign slt_res  = adder_raw[31] ^ ovf_flag;
    assign sltu_res = ~carry_flag;

    // Instantiate Shared Shifter Block
    logarithmic_shifter u_shifter (
        .in     (op_a),
        .shamt  (shamt),
        .alu_op (alu_op),
        .out    (shift_res)
    );

    // Output Result Multiplexer
    always_comb begin
        case (alu_op)
            pipeline_pkg::ALU_ADD,
            pipeline_pkg::ALU_SUB:    result = adder_raw[31:0];
            pipeline_pkg::ALU_AND:    result = op_a & op_b;
            pipeline_pkg::ALU_OR:     result = op_a | op_b;
            pipeline_pkg::ALU_XOR:    result = op_a ^ op_b;
            pipeline_pkg::ALU_SLL,
            pipeline_pkg::ALU_SRL,
            pipeline_pkg::ALU_SRA:    result = shift_res;
            pipeline_pkg::ALU_SLT:    result = {31'b0, slt_res};
            pipeline_pkg::ALU_SLTU:   result = {31'b0, sltu_res};
            pipeline_pkg::ALU_PASS_B: result = op_b;
            default:                  result = adder_raw[31:0];
        endcase
    end

    // Zero flag driven directly from final output result
    assign zero_flag = (result == 32'b0);

endmodule

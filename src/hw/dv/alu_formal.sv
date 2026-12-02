module alu_formal (
    input  logic [31:0]           op_a,
    input  logic [31:0]           op_b,
    input  pipeline_pkg::alu_op_e alu_op,
    output logic [31:0]           result,
    output logic                  zero_flag,
    output logic                  carry_flag,
    output logic                  ovf_flag
);
    alu dut (
        .op_a       (op_a),
        .op_b       (op_b),
        .alu_op     (alu_op),
        .result     (result),
        .zero_flag  (zero_flag),
        .carry_flag (carry_flag),
        .ovf_flag   (ovf_flag)
    );

    wire [4:0] shamt = op_b[4:0];

    always_comb begin
        // Constrain alu_op to defined enum values
        assume (
            (alu_op == pipeline_pkg::ALU_ADD)  ||
            (alu_op == pipeline_pkg::ALU_SUB)  ||
            (alu_op == pipeline_pkg::ALU_AND)  ||
            (alu_op == pipeline_pkg::ALU_OR)   ||
            (alu_op == pipeline_pkg::ALU_XOR)  ||
            (alu_op == pipeline_pkg::ALU_SLL)  ||
            (alu_op == pipeline_pkg::ALU_SRL)  ||
            (alu_op == pipeline_pkg::ALU_SRA)  ||
            (alu_op == pipeline_pkg::ALU_SLT)  ||
            (alu_op == pipeline_pkg::ALU_SLTU) ||
            (alu_op == pipeline_pkg::ALU_PASS_B)
        );

        // Result equivalence against behavioral SystemVerilog
        case (alu_op)
            pipeline_pkg::ALU_ADD: begin
                assert (result == (op_a + op_b));
            end
            pipeline_pkg::ALU_SUB: begin
                assert (result == (op_a - op_b));
            end
            pipeline_pkg::ALU_AND: begin
                assert (result == (op_a & op_b));
            end
            pipeline_pkg::ALU_OR: begin
                assert (result == (op_a | op_b));
            end
            pipeline_pkg::ALU_XOR: begin
                assert (result == (op_a ^ op_b));
            end
            pipeline_pkg::ALU_SLL: begin
                assert (result == (op_a << shamt));
            end
            pipeline_pkg::ALU_SRL: begin
                assert (result == (op_a >> shamt));
            end
            pipeline_pkg::ALU_SRA: begin
                assert (result == $unsigned($signed(op_a) >>> shamt));
            end
            pipeline_pkg::ALU_SLT: begin
                assert (result == {31'b0, ($signed(op_a) < $signed(op_b))});
            end
            pipeline_pkg::ALU_SLTU: begin
                assert (result == {31'b0, (op_a < op_b)});
            end
            pipeline_pkg::ALU_PASS_B: begin
                assert (result == op_b);
            end
            default: ;
        endcase

        // Zero flag matches output result
        assert (zero_flag == (result == 32'b0));

        // Branch-unit relies on ALU_SUB flags for BLT/BGE/BLTU/BGEU
        if (alu_op == pipeline_pkg::ALU_SUB) begin
            assert ((result[31] ^ ovf_flag) == ($signed(op_a) < $signed(op_b)));
            assert ((~carry_flag) == (op_a < op_b));
        end

        // Reachability covers for edge cases
        cover (alu_op == pipeline_pkg::ALU_ADD && zero_flag && carry_flag);
        cover (alu_op == pipeline_pkg::ALU_SUB && ovf_flag && !zero_flag);
        cover (alu_op == pipeline_pkg::ALU_SLT && result == 32'd1 && op_a[31] && !op_b[31]);
        cover (alu_op == pipeline_pkg::ALU_SLTU && result == 32'd1);
        cover (alu_op == pipeline_pkg::ALU_SRA && shamt == 5'd31 && op_a[31]);
        cover (alu_op == pipeline_pkg::ALU_PASS_B && result != 32'b0);
    end

endmodule

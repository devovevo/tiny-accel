module logarithmic_shifter_formal(
    input  logic [31:0] in,
    input  logic [4:0]  shamt,
    input  pipeline_pkg::alu_op_e alu_op,
    output logic [31:0] out
);
    logarithmic_shifter dut(
        .in(in),
        .shamt(shamt),
        .alu_op(alu_op),
        .out(out)
    );

    always_comb begin
        assume (
            (alu_op == pipeline_pkg::ALU_SLL) ||
            (alu_op == pipeline_pkg::ALU_SRL) ||
            (alu_op == pipeline_pkg::ALU_SRA)
        );

        case (alu_op)
            pipeline_pkg::ALU_SLL: begin
                assert (out == (in << shamt));
            end
            pipeline_pkg::ALU_SRL: begin
                assert (out == (in >> shamt));
            end
            pipeline_pkg::ALU_SRA: begin
                assert (out == $unsigned($signed(in) >>> shamt));
            end
            default: ;
        endcase

        cover (alu_op == pipeline_pkg::ALU_SLL && shamt == 5'd0);
        cover (alu_op == pipeline_pkg::ALU_SLL && shamt == 5'd31 && in[0]);
        cover (alu_op == pipeline_pkg::ALU_SRL && shamt == 5'd31 && in[31]);
        cover (alu_op == pipeline_pkg::ALU_SRA && shamt == 5'd31 && in[31]);
    end

endmodule

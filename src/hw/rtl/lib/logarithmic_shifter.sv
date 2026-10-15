// ==============================================================================
// 32-bit Dual-Direction Logarithmic Shifter
// Optimized for minimum area on SkyWater 130nm standard cell libraries
// ==============================================================================

module logarithmic_shifter
(
    input  logic [31:0] in,
    input  logic [4:0]  shamt,
    input  pipeline_pkg::alu_op_e alu_op,
    output logic [31:0] out
);

    logic is_left;
    logic is_sra;
    logic fill_bit;

    assign is_left  = (alu_op == pipeline_pkg::ALU_SLL);
    assign is_sra   = (alu_op == pipeline_pkg::ALU_SRA);
    assign fill_bit = is_sra ? in[31] : 1'b0;

    // Stage 0: Shift by 16
    logic [31:0] s0;
    always_comb begin
        if (shamt[4]) begin
            if (is_left) s0 = {in[15:0], 16'b0};
            else         s0 = {{16{fill_bit}}, in[31:16]};
        end else begin
            s0 = in;
        end
    end

    // Stage 1: Shift by 8
    logic [31:0] s1;
    always_comb begin
        if (shamt[3]) begin
            if (is_left) s1 = {s0[23:0], 8'b0};
            else         s1 = {{8{fill_bit}}, s0[31:8]};
        end else begin
            s1 = s0;
        end
    end

    // Stage 2: Shift by 4
    logic [31:0] s2;
    always_comb begin
        if (shamt[2]) begin
            if (is_left) s2 = {s1[27:0], 4'b0};
            else         s2 = {{4{fill_bit}}, s1[31:4]};
        end else begin
            s2 = s1;
        end
    end

    // Stage 3: Shift by 2
    logic [31:0] s3;
    always_comb begin
        if (shamt[1]) begin
            if (is_left) s3 = {s2[29:0], 2'b0};
            else         s3 = {{2{fill_bit}}, s2[31:2]};
        end else begin
            s3 = s2;
        end
    end

    // Stage 4: Shift by 1
    logic [31:0] s4;
    always_comb begin
        if (shamt[0]) begin
            if (is_left) s4 = {s3[30:0], 1'b0};
            else         s4 = {fill_bit, s3[31:1]};
        end else begin
            s4 = s3;
        end
    end

    assign out = s4;

endmodule

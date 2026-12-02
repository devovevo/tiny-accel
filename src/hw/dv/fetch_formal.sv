module fetch_formal #(
    parameter logic [31:0] RESET_VEC = 32'h0000_0000
)(
    input  logic              clk,
    input  logic              rst_n,

    // Instruction Wishbone Master
    wishbone_if.master        ibus,

    // Control from EX Stage
    input  logic              branch_taken,
    input  logic [31:0]       branch_target,

    // Pipeline Flow Control
    input  logic              stall_in,

    // Outputs to Decode
    output logic [31:0]       instr_out,
    output logic [31:0]       pc_out,
    output logic              instr_valid_out
);
    fetch dut(
        .clk(clk),
        .rst_n(rst_n),
        .ibus(ibus),
        .branch_taken(branch_taken),
        .branch_target(branch_target),
        .stall_in(stall_in),
        .instr_out(instr_out),
        .pc_out(pc_out),
        .instr_valid_out(instr_valid_out)
    );

    always_comb begin
        // We must always be fetching full words
        assert(ibus.sel == 4'b1111);
        // Read only
        assert(!ibus.we);
        // When we hit a branc must be invalid
        if (branch_taken) assert (!instr_valid_out);
        // If we're stalling bus should not be live
        if (stall_in) assert (!(ibus.cyc || ibys.stb));
    end

    reg f_past_valid = 1'b0;
    initial assume(!rst_n);
    always_ff begin
        f_past_valid <= 1'b1;

        // Can we increment our PC
        if (f_past_valid) begin
            _increment_: cover(pc_out == $past(pc_out) + 4);
        end

        // After branch pc must update
        if (f_past_valid) begin
            _branch_set_pc_: assert(:
        end
    end

endmodule;

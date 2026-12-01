// ==============================================================================
// Fetch Stage: Drives Wishbone instruction bus, maintains PC, handles branch redirects
// ==============================================================================
module fetch #(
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

    logic [31:0] pc_q, pc_d;
    logic [31:0] pc_out_q, pc_out_d;
    logic flushing_q;

    // Wishbone bus control: continuous read access
    // We only put cyc and stb high when we
    // actually want to make a request, so we
    // are not in reset and we are not stalled
    assign ibus.cyc      = rst_n && !stall_in;
    assign ibus.stb      = rst_n && !stall_in;
    assign ibus.we       = 1'b0;
    assign ibus.sel      = 4'b1111;
    assign ibus.addr     = {pc_q[31:2], 2'b00};
    assign ibus.data_mosi = 32'b0;

    assign pc_out = pc_out_q;
    assign instr_out = ibus.data_miso;
    assign instr_valid_out = ibus.ack && !branch_taken && !flushing_q;

    always_comb begin
        // Default both pcs stay the same
        pc_d = pc_q;
        pc_out_d = pc_out_q;

        // If branch we need to set both to target
        if (branch_taken) begin
            pc_d = branch_target;
        // Otherwise, if bus + pipe will let us
        // we continue
        end else if (!(ibus.stall || stall_in)) begin
            pc_d = pc_q + 4;
        end

        // If valid, we set output to the current
        // value
        if (ibus.ack) begin
            pc_out_d = pc_q;
        end
    end

    // PC Update Logic
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            pc_q <= RESET_VEC;
            pc_out_q <= RESET_VEC;
        end else begin
            pc_q <= pc_d;
            pc_out_q <= pc_out_d;
            flushing_q <= branch_taken;
        end
    end

endmodule

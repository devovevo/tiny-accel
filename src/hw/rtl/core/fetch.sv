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

    logic [31:0] pc_q;

    // Wishbone bus control: continuous read access
    assign ibus.cyc      = 1'b1;
    assign ibus.stb      = 1'b1;
    assign ibus.we       = 1'b0;
    assign ibus.sel      = 4'b1111;
    assign ibus.addr     = {pc_q[31:2], 2'b00};
    assign ibus.dat_mosi = 32'b0;

    // Output instruction and PC
    assign instr_out       = ibus.dat_miso;
    assign pc_out          = pc_q;
    assign instr_valid_out = ibus.ack && !branch_taken;

    // PC Update Logic
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_q <= RESET_VEC;
        end else if (branch_taken) begin
            pc_q <= branch_target;
        end else if (!stall_in && (ibus.ack || ibus.err)) begin
            pc_q <= pc_q + 32'd4;
        end
    end

endmodule

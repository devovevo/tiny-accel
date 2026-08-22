// ==============================================================================
// 8-Register Register File (RV32E subset: x0-x7)
// Synchronous write, asynchronous read from stored flip-flops.
// Parameterized compile-time reset for ASIC standard-cell optimization.
// ==============================================================================
module regfile #(
    parameter bit RESET_REGFILE = 1'b0
)(
    input  logic        clk,
    input  logic        rst_n,

    // Write Port
    input  logic        we,
    input  logic [2:0]  rd_addr,
    input  logic [31:0] rd_data,

    // Read Port 1
    input  logic [2:0]  rs1_addr,
    output logic [31:0] rs1_data,

    // Read Port 2
    input  logic [2:0]  rs2_addr,
    output logic [31:0] rs2_data
);

    // 7 registers of 32 bits each (x1 - x7). x0 is hardwired to 0.
    logic [31:0] registers [1:7];

    // Read Port 1 (x0 is hardwired to 0)
    assign rs1_data = (rs1_addr == 3'b000) ? 32'b0 : registers[rs1_addr];

    // Read Port 2 (x0 is hardwired to 0)
    assign rs2_data = (rs2_addr == 3'b000) ? 32'b0 : registers[rs2_addr];

    generate
        if (RESET_REGFILE) begin : gen_reset_rf
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    for (int i = 1; i <= 7; i++) begin
                        registers[i] <= 32'b0;
                    end
                end else if (we && (rd_addr != 3'b000)) begin
                    registers[rd_addr] <= rd_data;
                end
            end
        end else begin : gen_unreset_rf
            always_ff @(posedge clk) begin
                if (we && (rd_addr != 3'b000)) begin
                    registers[rd_addr] <= rd_data;
                end
            end
        end
    endgenerate

endmodule

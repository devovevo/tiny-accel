module regfile (
    input  wire        clk,
    input  wire        we,
    input  wire [3:0]  rs1_addr,
    input  wire [3:0]  rs2_addr,
    input  wire [3:0]  rd_addr,
    input  wire [31:0] rd_data,
    output wire [31:0] rs1_data,
    output wire [31:0] rs2_data
);

    // 16 registers of 32 bits each (RV32E)
    reg [31:0] registers [7];

    // Read Port 1 (x0 is hardwired to 0)
    assign rs1_data = (rs1_addr == 4'b0000) ? 32'b0 : registers[rs1_addr];

    // Read Port 2
    assign rs2_data = (rs2_addr == 4'b0000) ? 32'b0 : registers[rs2_addr];

    // Synchronous Write Port (x0 cannot be written)
    always @(posedge clk) begin
        if (we && (rd_addr != 4'b0000)) begin
            registers[rd_addr] <= rd_data;
        end
    end

endmodule

module flip_flop_sram_controller #(
    parameter integer DATA_WIDTH = 32,
    parameter integer MEM_SIZE = 2048,
    parameter integer WORD_ADDR_W = $clog2(MEM_SIZE)
)(
    input clk,
    input rst_n,

    wishbone_if.slave bus
);
    logic [DATA_WIDTH-1:0] mem [MEM_SIZE];

    initial begin
        $readmemh("mem.hex", mem);
        $display("mem[0] = 0x%h", mem[0]);
        $display("mem[1] = 0x%h", mem[1]);
        $display("mem[2] = 0x%h", mem[2]);
    end

    logic [WORD_ADDR_W-1:0] word_addr;
    logic out_of_bounds;

    assign word_addr = bus.addr[WORD_ADDR_W+1:2];
    assign out_of_bounds = (bus.addr >= (MEM_SIZE * 4));

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            bus.data_miso <= '0;
            bus.stall <= 1'b0;
            bus.ack <= 1'b0;
            bus.err <= 1'b0;
        end else begin
            bus.stall <= 1'b0;
            bus.ack <= 1'b0;
            bus.err <= out_of_bounds;

            if (bus.cyc && bus.stb && !out_of_bounds) begin
                bus.ack <= 1'b1;

                if (bus.we) begin
                    unique0 case (bus.sel)
                        4'b0001:
                            mem [word_addr] [7:0] <= bus.data_mosi[7:0];
                        4'b0010:
                            mem [word_addr] [15:8] <= bus.data_mosi[15:8];
                        4'b0100:
                            mem [word_addr] [23:16] <= bus.data_mosi[23:16];
                        4'b1000:
                            mem [word_addr] [31:24] <= bus.data_mosi[31:24];
                        4'b0011:
                            mem [word_addr] [15:0] <= bus.data_mosi[15:0];
                        4'b1100:
                            mem [word_addr] [31:16] <= bus.data_mosi[31:16];
                        4'b1111:
                            mem [word_addr] [31:0] <= bus.data_mosi[31:0];
                    endcase
                end else begin
                    bus.data_miso <= mem [word_addr];
                end
            end
        end
    end
endmodule;

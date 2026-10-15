module flip_flop_sram_controller #(
    parameter integer DATA_WIDTH = 32,
    parameter integer MEM_SIZE = 1000
)(
    input clk,
    input rst_n,

    wishbone_if.slave bus
);
    logic [DATA_WIDTH-1:0] mem [MEM_SIZE];

    initial begin
        $readmemh("mem_init.txt", mem);
    end

    logic out_of_bounds;
    assign out_of_bounds = bus.addr >= MEM_SIZE;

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
                            mem [bus.addr] [7:0] <= bus.data_mosi[7:0];
                        4'b0010:
                            mem [bus.addr] [15:8] <= bus.data_mosi[15:8];
                        4'b0100:
                            mem [bus.addr] [23:16] <= bus.data_mosi[23:16];
                        4'b1000:
                            mem [bus.addr] [31:24] <= bus.data_mosi[31:24];
                        4'b0011:
                            mem [bus.addr] [15:0] <= bus.data_mosi[15:0];
                        4'b1100:
                            mem [bus.addr] [31:16] <= bus.data_mosi[31:16];
                        4'b1111:
                            mem [bus.addr] [31:0] <= bus.data_mosi[31:0];
                    endcase
                end else begin
                    bus.data_miso <= mem [bus.addr];
                end
            end
        end
    end
endmodule;

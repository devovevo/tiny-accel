module core_wishbone_arbiter#(
    parameter int ADDR_WIDTH = 32,
    parameter int DATA_WIDTH = 32,
    parameter int SEL_WIDTH  = (DATA_WIDTH / 8)
)(
    input logic clk,
    input logic rst_n,

    wishbone_if.master fetch,
    wishbone_if.master mem,

    wishbone_if.slave bus
);
    typedef enum logic {
        CODE,
        MEM
    } source_e;
    source_e src_d, src_q;

    logic cyc;
    assign cyc = (src_q == CODE) ? fetch.cyc : mem.cyc;

    always_comb begin
        src_d = src_q;

        if (!cyc) begin
            if (fetch.cyc) begin
                src_d = CODE;
            end else if (mem.cyc) begin
                src_d = MEM;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            src_q <= CODE;
        end else begin
            src_q <= src_d;
        end
    end

    assign bus.cyc = cyc;
    assign bus.stb = (src_q == CODE) ? fetch.stb : mem.stb;
    assign bus.addr = (src_q == CODE) ? fetch.addr : mem.addr;
    assign bus.sel = (src_q == CODE) ? fetch.sel : mem.sel;
    assign bus.we = (src_q == CODE) ? fetch.we : mem.we;
    assign bus.mem_mosi = (src_q == CODE) ? fetch.mem_mosi : mem.mem_mosi;

    always_comb begin
        fetch.stall = 1'b1;
        fetch.ack = 1'b0;
        fetch.err = 1'b0;
        fetch.mem_miso = bus.mem_miso;

        mem.stall = 1'b1;
        mem.ack = 1'b0;
        mem.err = 1'b0;
        mem.mem_miso = bus.mem_miso;

        unique case (src_q)
            CODE: begin
                fetch.stall = bus.stall;
                fetch.ack = bus.ack;
                fetch.err = bus.err;
            end
            MEM: begin
                mem.stall = bus.stall;
                mem.ack = bus.ack;
                mem.err = bus.err;
            end
        endcase
    end

endmodule;

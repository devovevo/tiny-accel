module core_wishbone_arbiter#(
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 32,
    parameter int SEL_WIDTH  = (DATA_WIDTH / 8)
)(
    input logic clk,
    input logic rst_n,

    wishbone_if.master code,
    wishbone_if.master data,

    wishbone_if.slave bus
);
    typedef enum logic {
        CODE,
        DATA
    } source_e;
    source_e src_d, src_q;

    logic cyc;
    assign cyc = (src_q == CODE) ? code.cyc : data.cyc;

    always_comb begin
        src_d = src_q;

        if (!cyc) begin
            if (code.cyc) begin
                src_d = CODE;
            end else if (data.cyc) begin
                src_d = DATA;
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
    assign bus.stb = (src_q == CODE) ? code.stb : data.stb;
    assign bus.addr = (src_q == CODE) ? code.addr : data.addr;
    assign bus.sel = (src_q == CODE) ? code.sel : data.sel;
    assign bus.we = (src_q == CODE) ? code.we : data.we;
    assign bus.data_mosi = (src_q == CODE) ? code.data_mosi : data.data_mosi;

    always_comb begin
        code.stall = 1'b1;
        code.ack = 1'b0;
        code.err = 1'b0;
        code.data_miso = bus.data_miso;

        data.stall = 1'b1;
        data.ack = 1'b0;
        data.err = 1'b0;
        data.data_miso = bus.data_miso;

        unique case (src_q)
            CODE: begin
                code.stall = bus.stall;
                code.ack = bus.ack;
                code.err = bus.err;
            end
            DATA: begin
                data.stall = bus.stall;
                data.ack = bus.ack;
                data.err = bus.err;
            end
        endcase
    end

endmodule;

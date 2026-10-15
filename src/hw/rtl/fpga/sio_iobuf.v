module sio_iobuf #(
    parameter integer WIDTH = 4
)(
    inout  wire [WIDTH-1:0] sio_pad,
    input  wire [WIDTH-1:0] sio_o,
    output wire [WIDTH-1:0] sio_i,
    input  wire             sio_oe
);

    genvar i;
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : gen_sio_iobuf
            IOBUF sio_iobuf_inst (
                .O (sio_i[i]),
                .IO(sio_pad[i]),
                .I (sio_o[i]),
                .T (~sio_oe)
            );
        end
    endgenerate

endmodule

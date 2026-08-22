// ==============================================================================
// Memory Stage: Interfaces with Wishbone data bus, handles byte/half/word alignment
// and sign extension based on slimmed ex_mem_ctrl_t.
// ==============================================================================
import pipeline_pkg::*;

module memory (
    input  logic                          clk,
    input  logic                          rst_n,

    // Wishbone Data Bus Master
    wishbone_if.master                    dbus,

    // Pipeline Inputs (Slimmed Control Payload)
    input  pipeline_pkg::ex_mem_ctrl_t    ctrl_in,
    input  logic [31:0]                   alu_result_in,
    input  logic [31:0]                   store_data_in,

    // Outputs
    output logic [31:0]                   mem_result_out,
    output logic                          stall_out
);

    logic [1:0] addr_offset;
    assign addr_offset = alu_result_in[1:0];

    logic is_load, is_store;
    logic [3:0] sel;

    // Decode byte lane select and load/store state from pre-decoded mem_op
    always_comb begin
        is_load  = 1'b0;
        is_store = 1'b0;
        sel      = 4'b0000;

        case (ctrl_in.mem_op)
            pipeline_pkg::MEM_OP_LB, pipeline_pkg::MEM_OP_LBU: begin
                is_load = 1'b1;
                sel     = 4'b0001 << addr_offset;
            end
            pipeline_pkg::MEM_OP_LH, pipeline_pkg::MEM_OP_LHU: begin
                is_load = 1'b1;
                sel     = 4'b0011 << addr_offset;
            end
            pipeline_pkg::MEM_OP_LW: begin
                is_load = 1'b1;
                sel     = 4'b1111;
            end
            pipeline_pkg::MEM_OP_SB: begin
                is_store = 1'b1;
                sel      = 4'b0001 << addr_offset;
            end
            pipeline_pkg::MEM_OP_SH: begin
                is_store = 1'b1;
                sel      = 4'b0011 << addr_offset;
            end
            pipeline_pkg::MEM_OP_SW: begin
                is_store = 1'b1;
                sel      = 4'b1111;
            end
            default: ;
        endcase
    end

    // Wishbone bus master drives
    logic req_active;
    assign req_active = !ctrl_in.is_bubble && (is_load || is_store);

    assign dbus.cyc      = req_active;
    assign dbus.stb      = req_active;
    assign dbus.we       = is_store;
    assign dbus.addr     = {alu_result_in[31:2], 2'b00};
    assign dbus.sel      = sel;
    assign dbus.dat_mosi = store_data_in << (addr_offset * 8);

    // Stall if request is active and waiting for ACK/ERR
    assign stall_out = req_active && !(dbus.ack || dbus.err);

    // Shift and format read data
    logic [31:0] raw_read_shifted;
    assign raw_read_shifted = dbus.dat_miso >> (addr_offset * 8);

    logic [31:0] loaded_data;
    always_comb begin
        case (ctrl_in.mem_op)
            pipeline_pkg::MEM_OP_LB:  loaded_data = {{24{raw_read_shifted[7]}},  raw_read_shifted[7:0]};
            pipeline_pkg::MEM_OP_LBU: loaded_data = {24'b0,                      raw_read_shifted[7:0]};
            pipeline_pkg::MEM_OP_LH:  loaded_data = {{16{raw_read_shifted[15]}}, raw_read_shifted[15:0]};
            pipeline_pkg::MEM_OP_LHU: loaded_data = {16'b0,                      raw_read_shifted[15:0]};
            default:                  loaded_data = raw_read_shifted; // LW or pass-through
        endcase
    end

    // Output Result Mux: If load, output memory data; else pass-through ALU result
    assign mem_result_out = is_load ? loaded_data : alu_result_in;

endmodule

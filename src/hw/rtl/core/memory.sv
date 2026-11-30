// ==============================================================================
// Memory Stage: Interfaces with Wishbone data bus, handles byte/half/word alignment
// and sign extension based on slimmed ex_mem_ctrl_t.
// ==============================================================================
module memory (
    input clk,
    input rst_n,

    // Wishbone Data Bus Master
    wishbone_if.master             dbus,

    // Pipeline Inputs (Slimmed Control Payload)
    input  pipeline_pkg::ex_mem_ctrl_t ctrl_in,
    input  logic [31:0]            alu_result_in,
    input  logic [31:0]            store_data_in,

    // Outputs
    output logic [31:0]            mem_result_out,
    output logic                   stall_out
);

    // Are we actively servicing a request to avoid sampling
    // a false ack
    logic busy_q, busy_d;

    // Extract lower address bits for byte/halfword alignment
    wire [1:0] addr_offset = alu_result_in[1:0];

    // Determine active memory operations from slimmed control struct
    wire is_active  = !ctrl_in.is_bubble;
    wire is_read    = is_active && (
                         ctrl_in.mem_op == pipeline_pkg::MEM_OP_LB  ||
                         ctrl_in.mem_op == pipeline_pkg::MEM_OP_LBU ||
                         ctrl_in.mem_op == pipeline_pkg::MEM_OP_LH  ||
                         ctrl_in.mem_op == pipeline_pkg::MEM_OP_LHU ||
                         ctrl_in.mem_op == pipeline_pkg::MEM_OP_LW
                      );
    wire is_write   = is_active && (
                         ctrl_in.mem_op == pipeline_pkg::MEM_OP_SB ||
                         ctrl_in.mem_op == pipeline_pkg::MEM_OP_SH ||
                         ctrl_in.mem_op == pipeline_pkg::MEM_OP_SW
                      );

    // --------------------------------------------------------------------------
    // Wishbone Master Control Signals
    // --------------------------------------------------------------------------
    assign dbus.addr   = {alu_result_in[31:2], 2'b00}; // Word-aligned bus address
    assign dbus.we    = is_write;
    assign dbus.cyc   = is_read || is_write;
    assign dbus.stb   = (is_read || is_write) && !busy_q;

    // Stall hazard generation when waiting for Wishbone bus acknowledge
    assign stall_out  = (is_read || is_write) && !(busy_q && (dbus.ack || dbus.err));

    always_comb begin
        busy_d = busy_q;

        if (is_read || is_write) begin
            if (dbus.ack || dbus.err) begin
                busy_d = 1'b0;
            end else if (!dbus.stall) begin
                busy_d = 1'b1;
            end
        end else begin
            busy_d = 1'b0;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            busy_q <= 1'b0;
        end else begin
            busy_q <= busy_d;
        end
    end

    // --------------------------------------------------------------------------
    // Store Alignment & Select (SEL) Generation
    // Zero-cost bit concatenation eliminates multiplication hardware
    // --------------------------------------------------------------------------
    always_comb begin
        dbus.sel      = 4'b0000;
        dbus.data_mosi = 32'h0;

        if (is_write) begin
            case (ctrl_in.mem_op)
                pipeline_pkg::MEM_OP_SB: begin
                    dbus.sel      = 4'b0001 << addr_offset;
                    dbus.data_mosi = store_data_in << {addr_offset, 3'b000};
                end
                pipeline_pkg::MEM_OP_SH: begin
                    dbus.sel      = addr_offset[1] ? 4'b1100 : 4'b0011;
                    dbus.data_mosi = store_data_in << {addr_offset[1], 4'b0000};
                end
                pipeline_pkg::MEM_OP_SW: begin
                    dbus.sel      = 4'b1111;
                    dbus.data_mosi = store_data_in;
                end
                default: begin
                    dbus.sel      = 4'b1111;
                    dbus.data_mosi = store_data_in;
                end
            endcase
        end else if (is_read) begin
            case (ctrl_in.mem_op)
                pipeline_pkg::MEM_OP_LB, pipeline_pkg::MEM_OP_LBU: dbus.sel = 4'b0001 << addr_offset;
                pipeline_pkg::MEM_OP_LH, pipeline_pkg::MEM_OP_LHU: dbus.sel = addr_offset[1] ? 4'b1100 : 4'b0011;
                pipeline_pkg::MEM_OP_LW:          dbus.sel = 4'b1111;
                default:         dbus.sel = 4'b1111;
            endcase
        end
    end

    // --------------------------------------------------------------------------
    // Load Data Shift & Sign Extension
    // --------------------------------------------------------------------------
    wire [31:0] raw_read_shifted = dbus.data_miso >> {addr_offset, 3'b000};

    always_comb begin
        mem_result_out = alu_result_in;

        if (is_read) begin
            case (ctrl_in.mem_op)
                pipeline_pkg::MEM_OP_LB:  mem_result_out = {{24{raw_read_shifted[7]}},  raw_read_shifted[7:0]};
                pipeline_pkg::MEM_OP_LBU: mem_result_out = {24'h0,                       raw_read_shifted[7:0]};
                pipeline_pkg::MEM_OP_LH:  mem_result_out = {{16{raw_read_shifted[15]}}, raw_read_shifted[15:0]};
                pipeline_pkg::MEM_OP_LHU: mem_result_out = {16'h0,                       raw_read_shifted[15:0]};
                pipeline_pkg::MEM_OP_LW:  mem_result_out = raw_read_shifted;
                default: mem_result_out = raw_read_shifted;
            endcase
        end
    end

endmodule

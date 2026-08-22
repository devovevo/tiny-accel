// ==============================================================================
// Top-Level Processor Core: RV32E (8 Registers), 5-Stage In-Order Pipeline
// IF -> ID -> EX -> MEM -> WB
// Features slimmed pipeline payloads & compile-time selectable datapath resets.
// ==============================================================================
import rv32e_pkg::*;
import pipeline_pkg::*;

module core_top #(
    parameter logic [31:0] RESET_VEC      = 32'h0000_0000,
    parameter bit          RESET_DATAPATH = 1'b0,
    parameter bit          RESET_REGFILE  = 1'b0
)(
    input  logic              clk,
    input  logic              rst_n,

    // Instruction Wishbone Bus Master
    wishbone_if.master        ibus,

    // Data Wishbone Bus Master
    wishbone_if.master        dbus
);

    // -------------------------------------------------------------------------
    // Global Pipeline Control & Hazards
    // -------------------------------------------------------------------------
    logic branch_taken;
    logic [31:0] branch_target;
    logic mem_stall;
    logic load_use_stall;

    logic pipeline_stall;
    assign pipeline_stall = mem_stall;

    // -------------------------------------------------------------------------
    // 1. Fetch Stage (IF)
    // -------------------------------------------------------------------------
    logic [31:0] if_instr;
    logic [31:0] if_pc;
    logic        if_instr_valid;

    fetch #(
        .RESET_VEC(RESET_VEC)
    ) u_fetch (
        .clk             (clk),
        .rst_n           (rst_n),
        .ibus            (ibus),
        .branch_taken    (branch_taken),
        .branch_target   (branch_target),
        .stall_in        (pipeline_stall || load_use_stall),
        .instr_out       (if_instr),
        .pc_out          (if_pc),
        .instr_valid_out (if_instr_valid)
    );

    // --- IF/ID Pipeline Register ---
    logic [31:0] id_pc;
    logic [31:0] id_instr_raw;
    logic        id_instr_valid;

    // Control Path: Always cleanly reset
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            id_instr_valid <= 1'b0;
        end else if (!pipeline_stall) begin
            if (branch_taken) begin
                id_instr_valid <= 1'b0;
            end else if (!load_use_stall) begin
                id_instr_valid <= if_instr_valid;
            end
        end
    end

    // Data Path: Selectively reset based on RESET_DATAPATH
    generate
        if (RESET_DATAPATH) begin : gen_id_datapath_rst
            always_ff @(posedge clk) begin
                if (!rst_n) begin
                    id_pc        <= RESET_VEC;
                    id_instr_raw <= 32'h0000_0013; // NOP
                end else if (!pipeline_stall) begin
                    if (branch_taken) begin
                        id_pc        <= RESET_VEC;
                        id_instr_raw <= 32'h0000_0013;
                    end else if (!load_use_stall) begin
                        id_pc        <= if_pc;
                        id_instr_raw <= if_instr;
                    end
                end
            end
        end else begin : gen_id_datapath_norst
            always_ff @(posedge clk) begin
                if (!pipeline_stall) begin
                    if (branch_taken) begin
                        id_pc        <= RESET_VEC;
                        id_instr_raw <= 32'h0000_0013;
                    end else if (!load_use_stall) begin
                        id_pc        <= if_pc;
                        id_instr_raw <= if_instr;
                    end
                end
            end
        end
    endgenerate

    // -------------------------------------------------------------------------
    // 2. Decode Stage (ID) & Register File Read
    // -------------------------------------------------------------------------
    pipeline_pkg::instruction_t id_decoded;

    decode u_decode (
        .instr_in       (id_instr_raw),
        .instr_valid_in (id_instr_valid),
        .instr_out      (id_decoded)
    );

    // Register File
    logic [31:0] rf_rs1_data;
    logic [31:0] rf_rs2_data;
    logic        wb_rf_we;
    logic [2:0]  wb_rf_rd_addr;
    logic [31:0] wb_rf_rd_data;

    regfile #(
        .RESET_REGFILE(RESET_REGFILE)
    ) u_regfile (
        .clk      (clk),
        .rst_n    (rst_n),
        .we       (wb_rf_we),
        .rd_addr  (wb_rf_rd_addr),
        .rd_data  (wb_rf_rd_data),
        .rs1_addr (id_decoded.rs1),
        .rs1_data (rf_rs1_data),
        .rs2_addr (id_decoded.rs2),
        .rs2_data (rf_rs2_data)
    );

    // Forward declaration of EX stage instruction for load-use detection
    pipeline_pkg::instruction_t ex_instr;

    // Load-Use Hazard Detection
    always_comb begin
        load_use_stall = 1'b0;
        if (!ex_instr.is_bubble && (ex_instr.wb_arg == pipeline_pkg::WB_MEM) && (ex_instr.rd != 3'b000)) begin
            if ((id_decoded.rs1_used && (id_decoded.rs1 == ex_instr.rd)) ||
                (id_decoded.rs2_used && (id_decoded.rs2 == ex_instr.rd))) begin
                load_use_stall = 1'b1;
            end
        end
    end

    // --- ID/EX Pipeline Register ---
    logic [31:0] ex_pc;
    logic [31:0] ex_rs1_data;
    logic [31:0] ex_rs2_data;

    // Control Path Reset
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ex_instr.is_bubble <= 1'b1;
            ex_instr.wb_we     <= 1'b0;
            ex_instr.rd        <= 3'b000;
            ex_instr.rs1       <= 3'b000;
            ex_instr.rs2       <= 3'b000;
            ex_instr.rs1_used  <= 1'b0;
            ex_instr.rs2_used  <= 1'b0;
            ex_instr.alu_op    <= pipeline_pkg::ALU_ADD;
            ex_instr.alu_rs1_arg <= pipeline_pkg::ALU_RS1_ZERO;
            ex_instr.alu_rs2_arg <= pipeline_pkg::ALU_RS2_IMM;
            ex_instr.branch_op   <= pipeline_pkg::BR_NONE;
            ex_instr.mem_op      <= pipeline_pkg::MEM_OP_NOP;
            ex_instr.wb_arg      <= pipeline_pkg::WB_NONE;
        end else if (!pipeline_stall) begin
            if (branch_taken || load_use_stall) begin
                ex_instr <= pipeline_pkg::NOP;
            end else begin
                ex_instr <= id_decoded;
            end
        end
    end

    // Data Path Reset
    generate
        if (RESET_DATAPATH) begin : gen_ex_datapath_rst
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    ex_pc       <= RESET_VEC;
                    ex_rs1_data <= 32'b0;
                    ex_rs2_data <= 32'b0;
                end else if (!pipeline_stall) begin
                    if (branch_taken || load_use_stall) begin
                        ex_pc       <= RESET_VEC;
                        ex_rs1_data <= 32'b0;
                    ex_rs2_data <= 32'b0;
                    end else begin
                        ex_pc       <= id_pc;
                        ex_rs1_data <= rf_rs1_data;
                        ex_rs2_data <= rf_rs2_data;
                    end
                end
            end
        end else begin : gen_ex_datapath_norst
            always_ff @(posedge clk) begin
                if (!pipeline_stall) begin
                    if (branch_taken || load_use_stall) begin
                        ex_pc       <= RESET_VEC;
                        ex_rs1_data <= 32'b0;
                        ex_rs2_data <= 32'b0;
                    end else begin
                        ex_pc       <= id_pc;
                        ex_rs1_data <= rf_rs1_data;
                        ex_rs2_data <= rf_rs2_data;
                    end
                end
            end
        end
    endgenerate

    // -------------------------------------------------------------------------
    // 3. Execute Stage (EX) & Forwarding
    // -------------------------------------------------------------------------
    pipeline_pkg::ex_mem_ctrl_t mem_ctrl;
    pipeline_pkg::mem_wb_ctrl_t wb_ctrl;
    logic [31:0]  mem_result;
    logic [31:0]  wb_result;

    logic [1:0] fwd_rs1_sel;
    logic [1:0] fwd_rs2_sel;

    forwarding_unit u_fwd (
        .ex_rs1      (ex_instr.rs1),
        .ex_rs2      (ex_instr.rs2),
        .ex_rs1_used (ex_instr.rs1_used),
        .ex_rs2_used (ex_instr.rs2_used),
        .mem_rd      (mem_ctrl.rd),
        .mem_wb_we   (mem_ctrl.wb_we && !mem_ctrl.is_bubble),
        .wb_rd       (wb_ctrl.rd),
        .wb_wb_we    (wb_ctrl.wb_we && !wb_ctrl.is_bubble),
        .fwd_rs1_sel (fwd_rs1_sel),
        .fwd_rs2_sel (fwd_rs2_sel)
    );

    logic [31:0] ex_alu_result;
    logic [31:0] ex_store_data;

    execute u_execute (
        .instr_in          (ex_instr),
        .pc_in             (ex_pc),
        .rs1_data_rf       (ex_rs1_data),
        .rs2_data_rf       (ex_rs2_data),
        .mem_fwd_data      (mem_result),
        .wb_fwd_data       (wb_result),
        .fwd_rs1_sel       (fwd_rs1_sel),
        .fwd_rs2_sel       (fwd_rs2_sel),
        .alu_result_out    (ex_alu_result),
        .store_data_out    (ex_store_data),
        .branch_taken_out  (branch_taken),
        .branch_target_out (branch_target)
    );

    // --- EX/MEM Pipeline Register (Slimmed 11-bit Control Payload) ---
    logic [31:0] mem_alu_result;
    logic [31:0] mem_store_data;

    // Control Path Reset
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mem_ctrl <= pipeline_pkg::EX_MEM_NOP;
        end else if (!pipeline_stall) begin
            mem_ctrl.rd        <= ex_instr.rd;
            mem_ctrl.mem_op    <= ex_instr.mem_op;
            mem_ctrl.wb_arg    <= ex_instr.wb_arg;
            mem_ctrl.wb_we     <= ex_instr.wb_we;
            mem_ctrl.is_bubble <= ex_instr.is_bubble;
        end
    end

    // Data Path Reset
    generate
        if (RESET_DATAPATH) begin : gen_mem_datapath_rst
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    mem_alu_result <= 32'b0;
                    mem_store_data <= 32'b0;
                end else if (!pipeline_stall) begin
                    mem_alu_result <= ex_alu_result;
                    mem_store_data <= ex_store_data;
                end
            end
        end else begin : gen_mem_datapath_norst
            always_ff @(posedge clk) begin
                if (!pipeline_stall) begin
                    mem_alu_result <= ex_alu_result;
                    mem_store_data <= ex_store_data;
                end
            end
        end
    endgenerate

    // -------------------------------------------------------------------------
    // 4. Memory Stage (MEM)
    // -------------------------------------------------------------------------
    memory u_memory (
        .clk            (clk),
        .rst_n          (rst_n),
        .dbus           (dbus),
        .ctrl_in        (mem_ctrl),
        .alu_result_in  (mem_alu_result),
        .store_data_in  (mem_store_data),
        .mem_result_out (mem_result),
        .stall_out      (mem_stall)
    );

    // --- MEM/WB Pipeline Register (Slimmed 5-bit Control Payload) ---
    // Control Path Reset
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wb_ctrl <= pipeline_pkg::MEM_WB_NOP;
        end else if (!pipeline_stall) begin
            wb_ctrl.rd        <= mem_ctrl.rd;
            wb_ctrl.wb_we     <= mem_ctrl.wb_we;
            wb_ctrl.is_bubble <= mem_ctrl.is_bubble;
        end
    end

    // Data Path Reset
    generate
        if (RESET_DATAPATH) begin : gen_wb_datapath_rst
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    wb_result <= 32'b0;
                end else if (!pipeline_stall) begin
                    wb_result <= mem_result;
                end
            end
        end else begin : gen_wb_datapath_norst
            always_ff @(posedge clk) begin
                if (!pipeline_stall) begin
                    wb_result <= mem_result;
                end
            end
        end
    endgenerate

    // -------------------------------------------------------------------------
    // 5. Writeback Stage (WB)
    // -------------------------------------------------------------------------
    writeback u_writeback (
        .ctrl_in    (wb_ctrl),
        .result_in  (wb_result),
        .rf_we      (wb_rf_we),
        .rf_rd_addr (wb_rf_rd_addr),
        .rf_rd_data (wb_rf_rd_data)
    );

endmodule

package fetch_pkg;
    typedef struct packed {
        logic [31:0] instr;
        logic [31:0] pc;
        logic        instr_valid;
    } fetch_output_t;
endpackage

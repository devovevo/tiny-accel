package forwarding_pkg;
    typedef struct packed {
        logic        data_valid;
        logic [31:0] data;
        logic [2:0]  addr;
    } forwarding_t;
endpackage

package forwarding;
    typedef struct packed {
        logic data_valid;
        logic [310] data;
        logic [2:0] addr;
    } forwarding_t;
endpackage;

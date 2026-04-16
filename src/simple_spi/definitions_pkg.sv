package definitions_pkg;

    localparam  DATA_WIDTH = 8,     // data width of buffer
                RESET_BIT  = 0,     // index of RESET one-hot bit
                WAITE_BIT  = 1,     // index of WAITE one-hot bit
                LOAD_BIT   = 2,     // index of LOAD one-hot bit
                READY_BIT  = 3;     // index of READY one-hot bit

    // One-hot-0 state machine encoding
    typedef enum logic[2:0] {
        RESET = 3'b000,
        WAITE = 3'b001,
        LOAD  = 3'b010,
        READY = 3'b100
    } states_t;
    
    // One-hot state machine encoding
    // typedef enum logic[3:0] {
    //     RESET = 1 << RESET_BIT,     // set the RESET bit
    //     WAITE = 1 << WAITE_BIT,     // set the WAITE bit
    //     LOAD  = 1 << LOAD_BIT,      // set the LOAD bit
    //     READY = 1 << READY_BIT      // set the READY bit
    // } states_t;

endpackage
timeunit 1ns;
timeprecision 10ps;
parameter HALF_DUTY = 5;
parameter DATA_WIDTH = 4;

module top;
    // internal wires
    wire clk;
    
    // clock generator initialize
    clock_generator #(HALF_DUTY)            clock(.*);
    // interface initialize
    arbiter #(DATA_WIDTH)                   arb_ports(.*);
    
    // actual arbiter initailize
    // static_arbiter #(DATA_WIDTH)         DUT(.*);
    round_arbiter #(DATA_WIDTH)             DUT(.*);
    // dynamic_arbiter #(DATA_WIDTH)        DUT(.*);
    // testbech initialize
    tb_arbiter #(DATA_WIDTH)                tb(.*);

endmodule

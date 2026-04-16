////////////////////////////////////////////////////
// Slave Module Port List
////////////////////////////////////////////////////

module slave
(
    simple_ahb.slave_prots ahb,                     // Interface port with modport
    // other ports
    input  logic        s_clk,                      // slave clock
    input  logic        rstN,                       // reset, active low
    input  logic[7:0]   thing2,                     // misc signal; not part of bus
    output logic[7:0]   thing1                      // misc signal; not part of bus
);

    // ...; slave module functionality not shown
    
endmodule

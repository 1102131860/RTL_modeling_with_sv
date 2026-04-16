//////////////////////////////////////////////////////////
// Master Module Port List -- SystemVerilog-2012 style
//////////////////////////////////////////////////////////

module master
(
    simple_ahb.master_ports ahb,                // Interface port with modport
    // other ports
    input  logic        m_clk,                  // master clock
    input  logic        rstN,                   // reset, active low
    input  logic[7:0]   thing1,                 // misc signal; not part of bus
    output logic[7:0]   thing2                  // misc signal; not part of bus
);

    // ...; master module functionality not shown 
    
endmodule

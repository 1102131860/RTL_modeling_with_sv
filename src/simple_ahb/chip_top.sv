//////////////////////////////////////////////////////////
// Top-level Netlist Module -- SystemVerilog-2012 style
//////////////////////////////////////////////////////////

module chip_top;
    logic       m_clk;                              // master clock
    logic       s_clk;                              // slave clock
    logic       hclk;                               // AHB bus clok
    logic       hresetN;                            // AHB bus reset, active low
    logic       chip_rstN;                          // reset, active low
    logic[7:0]  thing1;                             // misc signal; not part of bus
    logic[7:0]  thing2;                             // misc signal; not part of bus

    simple_ahb #(.DWIDTH(32)) ahb1(.hclk(hclk),     // Instantiate the interface, just like a module
                                   .hresetN(hresetN)
                                  );
    
    // Instantiate master and connect the interface instance to the interface port
    master m(.ahb(ahb1),                            // Connect the interface instance name to master's interface port
             .rstN(chip_rstN),
             .m_clk,                                // dot-name connection shortcut for the other ports
             .thing1,
             .thing2
            );

    // Instantiate slave and connnect the interface instance to the interface port
    slave s(.ahb(ahb1),                             // Connect the interface instance name to slave's interface port
            .rstN(chip_rstN),
            .*                                      // wildcard connection shortcut for the other ports
            );
    
    // ...; remaining chip-level code not shown

endmodule

class Packet;
    // The random variables
    rand  bit [31:0] src, dst, data[8];
    randc bit [7:0]  kind;                      // random cyclic
    // Limit the values for src
    constraint c {src > 10;
                  src < 15;}
    
endclass //Packet

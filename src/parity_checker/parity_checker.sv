// Parity checker using even parity (the combined data value
// plus parity bit should have an even number of bits set to 1)

module parity_checker
    import definitions_pkg::*;
(
    input  data_t    data_in,        // 5-bit structure input
    input  logic     clk,            // clock input
    input  logic     rstN,           // active-low asychronous reset
    output logic     error           // set if parity error detected
);

    always_ff @(posedge clk or negedge rstN)
        if (!rstN)
            error <= 0;
        else                         // reduction-XOR returns 1 if an odd number of bits are set in the combined data and parity_bit
            error <= ^{data_in.parity_bit, data_in.data};
        
endmodule

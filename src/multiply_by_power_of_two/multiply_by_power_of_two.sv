//
// Multiply by a power of two operation by shifting an N-bit
// bus left by a variable number of times; no overflow
//

// The $clog2 system function in this example is used to calculate the width of
// the base2exp input port

module moduleName 
# (parameters N = 8) 
(
    input  logic[N-1:0]         data_in,            // N-bit input
    input  logic[$clog2(N)-1:0] base2exp,           // ceiling log2 of N
    output logic[N-1:0]         data_out            // N-bit output
);

    assign data_out = data_in << base2exp;          // shift left

endmodule

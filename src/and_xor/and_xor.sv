module and_xor
    import definitions_pkg::*;
# (parameter N = 4)             // operands size (default 8-bits)
(
    input  mode_t        mode,      // 1-bit enumerated input
    input  logic[N-1:0]  a, b,      // scalable input size
    output logic[N-1:0]  result     // scalable output size
);

    always_comb
        case (mode)
            AND_OP : result = a & b; 
            XOR_OP : result = a ^ b; 
        endcase
    
endmodule

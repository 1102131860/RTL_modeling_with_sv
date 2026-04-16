module LZC_4_bits 
(
    input  logic[3:0]   data,
    output logic        a,
    output logic[1:0]   q
);

    // a = (~data[0]) & (~data[1]) & (~data[2]) & (~data[3])
    assign a = ~(|data);
    // q0 = (~data[3] & data[2]) | (~data[3] & ~data[1]) = ~data[3] & (data[2] | ~data[1])
    // q1 = ~(data[3] | data[2])
    assign q = {~(data[3] | data[2]), ~data[3] & (data[2] | ~data[1])};

endmodule

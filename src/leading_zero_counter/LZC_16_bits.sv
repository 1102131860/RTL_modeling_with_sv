module LZC_16_bits
(
    input  logic[15:0]      data,
    output logic            a,
    output logic[3:0]       q
);

    logic[3:0] as;
    logic[1:0] qs[3:0], q3q2, q1q0;

    LZC_4_bits lzc4_0(.data(data[3:0]),   .a(as[0]), .q(qs[0]));
    LZC_4_bits lzc4_1(.data(data[7:4]),   .a(as[1]), .q(qs[1]));
    LZC_4_bits lzc4_2(.data(data[11:8]),  .a(as[2]), .q(qs[2]));
    LZC_4_bits lzc4_3(.data(data[15:12]), .a(as[3]), .q(qs[3]));
    
    // select q1q0
    assign q1q0 = ~as[3] ? qs[3] : (~as[2] ? qs[2] : (~as[1] ? qs[1] : qs[0]));
    // q2 = a3 & (~a2 | (a1 & ~a0))
    // q3 = a3 & a2 & (~a1 | ~a0)
    assign q3q2 = {as[3] & as[2] & (~as[1] | ~as[0]), as[3] & (~as[2] | (as[1] & ~as[0]))};
    assign q = {q3q2, q1q0};

    // all the as are 1, then there will be 16 0s
    assign a = &as;

endmodule

module fdcN
# (parameter N = 10)
(
    input  logic            clk, en, rst,
    input  logic[N-1:0]     a,
    output logic[N-1:0]     y
);

    genvar i;
    generate
        for (i = 0; i < N; i++) begin : gen_fdcN
            // input  logic d, clk, ce, rst,
            // output logic q
            fdce ds(.d(a[i]),
                    .q(y[i]),
                    .ce(en),
                    .*
                    );
        end
    endgenerate
    
endmodule
module fdce
(
    input  logic d, clk, ce, rst,
    output logic q
);

    always_ff @(posedge clk)
        if (rst)
            q <= '0;
        else if (ce)
            q <= d;
    
endmodule

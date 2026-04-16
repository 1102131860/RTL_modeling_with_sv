module counter_ddr
#(parameter N = 100000)
(
    input  logic clk, rstN,
    output logic[$clog2(N)-1:0] out
);

    //////////////////////////////////////////
    // This method cannot be synthesize!!!
    //////////////////////////////////////////
    logic clk_delay, clk_edge;

    always_ff @(posedge clk)                // if 1 delay is not enough, you can add multiple delays
        clk_delay <= clk;                   // clk_d1 <= clk; clk_d2 <= clk_d1; clk_d3 <= clk_d2;

    assign clk_edge = clk ^ clk_delay;

    always_ff @(posedge clk or negedge rstN)
        if (!rstN)
            out <= '0;
        else if (clk_edge)
            out <= (out < N - 1) ? out + 1 : '0;

    ////////////////////////////////////////
    // A synthesised method!!!
    ///////////////////////////////////////
    // logic[$clog2(N)-1:0] out_pos, out_neg;

    // // Negative edge of clk
    // always_ff @(negedge clk or negedge rstN)
    //     if (!rstN)
    //         out_neg <= '0;
    //     else if (clk_edge)
    //         out_neg <= (out_pos < N - 1) ? out_pos + 1 : '0;

    // // Positive edge of clk
    // always_ff @(posedge clk or negedge rstN)
    //     if (!rstN)
    //         out_pos <= '0;
    //     else if (clk_edge)
    //         out_pos <= (out_neg < N - 1) ? out_neg + 1 : '0;

    // assign out = out_pos;

endmodule

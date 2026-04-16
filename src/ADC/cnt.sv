module cnt
# (
    parameter N = 32,
    parameter lmt = 2**N - 1
)
(
    input  logic            load, en, rst, clk,
    input  logic[N-1:0]     data,
    output logic            tc,
    output logic[N-1:0]     out
);

    always_ff @(posedge clk)
        if (rst)
            out <= '0;
        else if (load)
            out <= data;
        else if (en)
            out <= out + 1;

    always_ff @(posedge clk)
        if (rst)
            tc <= '0;
        else
            tc <= (out == lmt);

endmodule
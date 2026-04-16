module clk_freq_div_odd_N #(
    parameter DIV = 3
) (
    input  logic clk_i,
    input  logic rst_n,
    output logic clk_o
);
    localparam HALF_DIV = DIV >> 1;

    logic [$clog2(DIV)-1:0] counter_p, counter_n;
    logic clk_p, clk_n;

    always_ff @(posedge clk_i or negedge rst_n) begin
        if (~rst_n)                     counter_p <= '0;
        else if (counter_p < DIV - 1)   counter_p <= counter_p + 1'b1;
        else                            counter_p <= '0;
    end

    always_ff @(negedge clk_i or negedge rst_n) begin
        if (~rst_n)                     counter_n <= '0;
        else if (counter_n < DIV - 1)   counter_n <= counter_n + 1'b1;
        else                            counter_n <= '0;
    end

    always_ff @(posedge clk_i or negedge rst_n) begin
        if (~rst_n)                     clk_p <= '0;
        else if (counter_p == HALF_DIV) clk_p <= ~clk_p;
    end

    always_ff @(negedge clk_i or negedge rst_n) begin
        if (~rst_n)                     clk_n <= '0;
        else if (counter_n == DIV - 1)  clk_n <= ~clk_n;
    end

    assign clk_o = clk_p ^ clk_n;

endmodule

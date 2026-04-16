module clock_generator # (
    parameter N = 5
)(
    output logic clk
);

    logic local_clk;
    initial local_clk = '0;
    always #N local_clk = ~local_clk;

    assign clk = local_clk;

endmodule

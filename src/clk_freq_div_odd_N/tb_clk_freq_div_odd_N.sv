module tb_clk_freq_div_odd_N;
    localparam CLK_PERIOD = 10;
    localparam DIV = 3;

    logic clk_i;
    logic rst_n;
    logic clk_o;

    clk_freq_div_odd_N #(.DIV(DIV)) dut (
        .clk_i (clk_i),
        .rst_n (rst_n),
        .clk_o (clk_o)
    );

    initial begin
        clk_i = '0;
        forever #(CLK_PERIOD / 2) clk_i = ~clk_i;
    end

    initial begin
        $fsdbDumpfile("clk_freq_div_odd_N.fsdb");
        $fsdbDumpon;
        $fsdbDumpvars(0, tb_clk_freq_div_odd_N, "+mda", "+all", "+trace_process");
    end


    initial begin
        rst_n <=1'bx;
        @(negedge clk_i);
        rst_n <= 1'b0;
        repeat (3) @(negedge clk_i);
        rst_n <= 1'b1;
        
        repeat(50) @(negedge clk_i);
        rst_n <= 1'b0;
        repeat(3) @(negedge clk_i);
        rst_n <= 1'b1;

        repeat(25) @(negedge clk_i);
        $finish();
    end

endmodule

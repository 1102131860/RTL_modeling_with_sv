module top #(
    parameter real CLK_PERIOD_TX = 10,
    parameter real CLK_PERIOD_RX = 15,
    parameter real CLK_OFFSET_TX = 0,
    parameter real CLK_OFFSET_RX = 5,
    parameter int  DATA_WIDTH = 8
);
    logic clk_tx, clk_rx;

    initial begin
        clk_tx = 1'b0;
        #CLK_OFFSET_TX;
        forever #(CLK_PERIOD_TX/2) clk_tx = ~clk_tx;
    end

    initial begin
        clk_rx = 1'b0;
        #CLK_OFFSET_RX;
        forever #(CLK_PERIOD_RX/2) clk_rx = ~clk_rx;
    end

    // Instantiate test interface
    test_if #(DATA_WIDTH) tb_if (.*);

    // Instantiate wrapper DUT
    wrapper #(DATA_WIDTH) dut (
        .rstn_tx   (tb_if.rstn_tx),
        .rstn_rx   (tb_if.rstn_rx),
        .valid_tx  (tb_if.valid_tx),
        .data_tx   (tb_if.data_tx),
        .valid_rx  (tb_if.valid_rx),
        .data_rx   (tb_if.data_rx),
        .ready_tx  (tb_if.ready_tx),
        .*
    );

    // Instantiate testbench
    test #(DATA_WIDTH) tb (.*);
    
endmodule

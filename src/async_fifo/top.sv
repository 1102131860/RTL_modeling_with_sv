module top;
    localparam real CLK_PERIOD_TX = `CLK_PERIOD_TX;
    localparam real CLK_PERIOD_RX = `CLK_PERIOD_RX;
    localparam real CLK_OFFSET_TX = `CLK_OFFSET_TX;
    localparam real CLK_OFFSET_RX = `CLK_OFFSET_RX;
    localparam int  DATA_WIDTH    = `DATA_WIDTH;
    localparam int  FIFO_DEPTH    = `FIFO_DEPTH;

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
    test_if #(
        .DATA_WIDTH(DATA_WIDTH)
    ) tb_if (.*);

    // Instantiate testbench
    test #(
        .DATA_WIDTH(DATA_WIDTH), 
        .FIFO_DEPTH(FIFO_DEPTH)
    ) tb (.*);

    // Instantiate async FIFO DUT
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH), 
        .FIFO_DEPTH(FIFO_DEPTH)
    ) dut ( 
        .rstn_i     (tb_if.rstn),
        .wr_clk_i   (clk_tx),
        .rd_clk_i   (clk_rx),
        .wr_en_i    (tb_if.wr_en),
        .wr_data_i  (tb_if.wr_data),
        .full_o     (tb_if.full),
        .rd_en_i    (tb_if.rd_en),
        .rd_data_o  (tb_if.rd_data),
        .empty_o    (tb_if.empty)
    );
    
endmodule

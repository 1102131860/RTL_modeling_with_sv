interface test_if #(
    parameter int DATA_WIDTH = 8
)(
    input  logic                clk_tx,
    input  logic                clk_rx
);
    // Signals between TB and DUT
    logic                       rstn;
    logic                       wr_en, rd_en;
    logic [DATA_WIDTH-1:0]      wr_data, rd_data;
    logic                       full, empty;

    modport DUT (
        input  clk_tx, clk_rx, rstn, wr_en, rd_en, wr_data,
        output rd_data, full, empty
    );

    clocking cb_tx @(negedge clk_tx);
        output wr_en, wr_data;
        input  full;
    endclocking

    clocking cb_rx @(negedge clk_rx);
        output rd_en;
        input  rd_data, empty;
    endclocking

    modport TB (
        input    clk_tx, clk_rx, rd_data, full, empty,
        output   rstn, wr_en, rd_en, wr_data,
        clocking cb_tx,
        clocking cb_rx
    );
    
endinterface

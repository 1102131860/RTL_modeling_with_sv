interface test_if #(
    parameter DATA_WIDTH = 8
) (
    input  logic                    clk_tx,
    input  logic                    clk_rx
);
    // Signals between TB and DUT
    logic                           rstn_tx, rstn_rx;
    logic                           valid_tx, ready_tx, valid_rx;
    logic [DATA_WIDTH-1:0]          data_tx, data_rx;

    modport DUT (
        input  clk_tx, clk_rx, rstn_tx, rstn_rx, valid_tx, data_tx,
        output ready_tx, valid_rx, data_rx
    );

    clocking cb_tx @(negedge clk_tx);
        output rstn_tx, valid_tx, data_tx;
        input  ready_tx;
    endclocking

    clocking cb_rx @(negedge clk_rx);
        output rstn_rx;
        input  valid_rx, data_rx;
    endclocking

    modport TB (
        input  clk_tx, clk_rx, ready_tx, valid_rx, data_rx,
        output rstn_tx, rstn_rx, valid_tx, data_tx,
        clocking cb_tx,
        clocking cb_rx
    );
    
endinterface

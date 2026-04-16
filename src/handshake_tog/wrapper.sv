module wrapper #(
    parameter DATA_WIDTH = 8
) (
    input  logic                    clk_tx,
    input  logic                    clk_rx,
    input  logic                    rstn_tx,
    input  logic                    rstn_rx,
    input  logic                    valid_tx,
    input  logic [DATA_WIDTH-1:0]   data_tx,
    output logic                    valid_rx,
    output logic [DATA_WIDTH-1:0]   data_rx,
    output logic                    ready_tx
);
    // Handshake signals
    logic                           ack, req;
    logic [DATA_WIDTH-1:0]          data;

    transmitter #(DATA_WIDTH) tx (
        .clk_i   (clk_tx),
        .rstn_i  (rstn_tx),
        .valid_i (valid_tx),
        .data_i  (data_tx),
        .ack_i   (ack),
        .req_o   (req),
        .data_o  (data),
        .ready_o (ready_tx)
    );

    receiver #(DATA_WIDTH) rx (
        .clk_i   (clk_rx),
        .rstn_i  (rstn_rx),
        .req_i   (req),
        .data_i  (data),
        .ack_o   (ack),
        .data_o  (data_rx),
        .valid_o (valid_rx)
    );

endmodule

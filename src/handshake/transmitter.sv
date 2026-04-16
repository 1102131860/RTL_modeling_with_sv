module transmitter #(
    parameter DATA_WIDTH = 8
) (
    input  logic                    clk_i,
    input  logic                    rstn_i,
    input  logic                    en_i,
    input  logic [DATA_WIDTH-1:0]   data_i,
    input  logic                    ack_i,
    output logic                    req_o,
    output logic [DATA_WIDTH-1:0]   data_o
);
    logic sync_ack_r1, sync_ack_r2;

    // Input asynchronous signal ack synchronizer
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i)
            {sync_ack_r1, sync_ack_r2} <= 2'b00;
        else
            {sync_ack_r1, sync_ack_r2} <= {ack_i, sync_ack_r1};

    // Load data
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i)
            data_o <= '0;
        // don't load when handshaking
        else if (en_i && !req_o && !sync_ack_r2)
            data_o <= data_i;

    // Control output signal req
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i)
            req_o <= 1'b0;
        else if (en_i && !sync_ack_r2)
            req_o <= 1'b1;
        else if (sync_ack_r2)
            req_o <= 1'b0;

endmodule

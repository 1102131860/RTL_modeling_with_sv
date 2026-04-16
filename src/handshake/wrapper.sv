module wrapper #(
    parameter DATA_WIDTH = 8
) (
    input  logic                    clk_tx,
    input  logic                    clk_rx,
    input  logic                    rstn_tx,
    input  logic                    rstn_rx,
    input  logic                    en_tx,
    input  logic [DATA_WIDTH-1:0]   data_tx,
    output logic                    valid_rx,
    output logic [DATA_WIDTH-1:0]   data_rx
);
    // Handshake signals
    logic                           ack, req;
    logic [DATA_WIDTH-1:0]          data;

    transmitter #(DATA_WIDTH) tx (
        .clk_i   (clk_tx),
        .rstn_i  (rstn_tx),
        .en_i    (en_tx),
        .data_i  (data_tx),
        .ack_i   (ack),
        .req_o   (req),
        .data_o  (data)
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

    ///////////////////////////////////////////////
    // Concurrent Assertions
    ///////////////////////////////////////////////

    // For transmitter
    // DATA should remain stable (starts from next cycle "|=>") while REQ is high
    property p_data_stable_while_req;
        @(posedge clk_tx)
            rstn_tx && req |=> $stable(data) until !req;
    endproperty

    // When EN_TX rises, REQ should be asserted within 1 to 4 clk_tx cycles
    property p_en_tx_leads_to_req;
        @(posedge clk_tx)
            rstn_tx && $rose(en_tx) |-> ##[1:4] req;
    endproperty

    // After ACK is received, REQ should be deasserted within 1 to 4 clk_tx cycles
    property p_deassert_req_after_ack;
        @(posedge clk_tx)
            rstn_tx && $rose(ack) |-> ##[1:4] $fell(req);
    endproperty

    // For receiver
    // When VALID_RX is high, DATA_RX should match DATA sent
    property p_valid_rx_data_match;
        @(posedge clk_rx)
            rstn_rx && valid_rx |-> (data_rx == data);
    endproperty

    // When REQ is asserted, ACK should be received within 1 to 4 clk_rx cycles
    property p_req_eventually_ack;
        @(posedge clk_rx)
            rstn_rx && $rose(req) |-> ##[1:4] $rose(ack);
    endproperty

    // After REQ is deasserted, ACK should be deasserted within 1 to 4 clk_rx cycles
    property p_deassert_ack_after_req;
        @(posedge clk_rx)
            rstn_rx && $fell(req) |-> ##[1:4] $fell(ack);
    endproperty

    // Assert the properties
    data_stable_while_req_a : assert property (p_data_stable_while_req)
        else $error("@%0t: DATA changed while REQ is high", $realtime);

    en_tx_leads_to_req_a : assert property (p_en_tx_leads_to_req)
        else $error("@%0t: EN_TX rose but REQ not asserted within 1-4 cycles", $realtime);

    deassert_req_after_ack_a : assert property (p_deassert_req_after_ack)
        else $error("@%0t: ACK received but REQ not deasserted within 1-4 cycles", $realtime);

    valid_rx_data_match_a : assert property (p_valid_rx_data_match)
        else $error("@%0t: DATA mismatch between link and RX output when VALID_RX is high", $realtime);

    req_eventually_ack_a : assert property (p_req_eventually_ack)
        else $error("@%0t: REQ not acknowledged (ACK) within 1-4 cycles", $realtime);
    
    deassert_ack_after_req_a : assert property (p_deassert_ack_after_req)
        else $error("@%0t: REQ deasserted but ACK not deasserted within 1-4 cycles", $realtime);
    
endmodule

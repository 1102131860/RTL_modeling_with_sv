module sender
#(parameter N = 8)
(
    input  logic            clkA, rstN
    input  logic            enable,         // enable sending
    input  logic            ack,            // input asynchronous signal (Double flip-flop synchronizer)
    input  logic[N-1:0]     data_in,
    output logic            req,            // output asynchronous signal
    output logic[N-1:0]     data_out
);

    logic ack_tmp, ack_synced;              // double flip-flops
    logic sending;                          // state

    always_ff @(posedge clkA or negedge rstN)
        if (!rstN) begin
            data_out    <= '0;
            req         <= '0;
            sending     <= '0;
        end
        else if (enable && !sending) begin      // send data
            data_out    <= data_in;
            req         <= '1;
            sending     <= '1;
        end
        else if (sending && ack_synced) begin   // use sending to set or reset req signal
            req         <= '0;
            sending     <= '0;
        end

    always_ff @(posedge clkA or negedge rstN)
        if (!rstN) begin
            ack_tmp     <= '0;
            ack_synced  <= '0;
        end
        else begin
            ack_tmp     <= ack;
            ack_synced  <= ack_tmp;
        end
    
endmodule

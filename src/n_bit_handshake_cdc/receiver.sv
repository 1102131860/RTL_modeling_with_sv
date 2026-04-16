module receiver
#(parameter N = 8)
(
    input  logic            clkB, rstN,
    input  logic            req,                // input asynchronous signal (Double flip-flop synchronizer)
    input  logic[N-1:0]     data_in,
    output logic            ack,                // output asynchronous signal
    output logic[N-1:0]     data_out,
    output logic            data_valid          // indicate output data valid or not
);

    logic req_tmp, req_synced;                  // double flip-flops
    logic receiving;                            // state

    always_ff @(posedge clkB or negedge rstN)
        if (!rstN) begin
            data_valid  <= '0;
            data_out    <= '0;
            ack         <= '0;
            receiving   <= '0;
        end
        else if (!receiving && req_synced) begin    // hasn't receievd data and sender sets req
            data_valid  <= '1;
            data_out    <= data_in;
            ack         <= '1;
            receiving   <= '1;
        end
        else if (receiving && !req_synced) begin    // has received data and sender resets req
            data_valid  <= '0;
            ack         <= '0;
            receiving   <= '0;                      // for continous receiving
        end

    always_ff @(posedge clkB or negedge rstN)
        if (!rstN) begin
            req_tmp     <= '0;
            req_synced  <= '0;
        end
        else begin
            req_tmp     <= req;
            req_synced  <= req_tmp;
        end
    
endmodule

module asychronous_reset_sychronizer 
# (parameter N = 8)
(
    input  logic        clk, rstN,
    input  logic[N-1:0] input_data,
    output logic[N-1:0] output_data
);
    // Double flip-flop synchronizer
    logic rstN_temp, rstN_synced;

    // Synchronize asychronous reset signal
    always_ff @(posedge clk or negedge rstN)
        if (!rstN) begin                            // asynchronous active-low reset
            rstN_temp   <= '0;
            rstN_synced <= '0;
        end
        else begin
            rstN_temp   <= '1;                      // first buffer, begin end of reset
            rstN_synced <= rstN_temp;               // second buffer, stabilize reset
        end
    
    // N-bit flip-flop with sychronized rstN
    always_ff @(posedge clk)                        // It's no longer an asynchronous rstN
        if (!rstN_synced)                           // the judgement now becomes sychronized rstN
            output_data <= '0;
        else
            output_data <= input_data;
    
endmodule

module jcounter 
(
    input  logic      clk, rstN,
    output logic[0:3] cnt
);

    always_ff @(posedge clk)
        if (!rstN)                      // synchronous active-low reset
            cnt <= '0;
        else begin
            cnt[0] <= ~cnt[3];          // shift the count
            cnt[1] <= cnt[0];           // must use non-blocking assignment (<=)
            cnt[2] <= cnt[1];
            cnt[3] <= cnt[2];
        end

    /* The order doesn't matter
    always_ff @(posedge elk)
        if (!rstN) cnt <= '0;           // reset
        else       cnt[0] <= ~cnt[3];   // store

    always_ff @(posedge elk)
        if (!rstN) cnt <= '0;           // reset
        else       cnt[1] <= cnt[0];    // store

    always_ff @(posedge elk)
        if (!rstN) cnt <= '0;           // reset
        else       cnt[2] <= cnt[1];    // store
    
    always_ff @(posedge elk)
        if (!rstN) cnt <= '0;           // reset
        else       cnt[3] <= cnt[2];    // store
    */
    
endmodule
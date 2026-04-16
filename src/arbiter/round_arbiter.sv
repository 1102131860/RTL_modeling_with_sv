// round_arbitration
module round_arbiter #(
    parameter N = 4
)(
    arbiter.DUT_ports arb_ports
);
    int last_idx, idx;
    int i, j;

    always_ff @(posedge arb_ports.clk or negedge arb_ports.rstN)
        if (!arb_ports.rstN) begin
            arb_ports.grants    <= '0;
            last_idx            <= N-1;                             // the first idx after reset will be 0
        end else begin
            arb_ports.grants    <= '0;
            for (i = 1; i <= N; i++) begin                          // starting from next one of last_idx
                j = last_idx + i;
                idx = (j < N) ? j : j - N;
                if (arb_ports.requests[idx]) begin
                    arb_ports.grants[idx]   <= '1;
                    last_idx                <= idx;
                    break;
                end
            end
        end

endmodule

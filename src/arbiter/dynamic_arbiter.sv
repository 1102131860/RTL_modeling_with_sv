// dynamic_arbitration
module dynamic_arbiter #(
    parameter N = 4
)(
    arbiter.DUT_ports arb_ports
);
    int priority_array[0:N-1];
    int idx;
    int i, j;

    always_ff @(posedge arb_ports.clk or negedge arb_ports.rstN)
        if (!arb_ports.rstN) begin
            arb_ports.grants <= '0;
            for (int i = 0; i < N; i++)
                priority_array[i] <= i;                             // access order from 0 to N-1
        end else begin
            arb_ports.grants <= '0;
            for (i = 0; i < N; i++) begin
                idx = priority_array[i];
                if (arb_ports.requests[idx]) begin
                    arb_ports.grants[idx] <= '1;
                    for (j = idx; j > 0; j--)
                        priority_array[j] <= priority_array[j-1];
                    priority_array[0] <= idx;
                    break;
                end
            end
        end

endmodule

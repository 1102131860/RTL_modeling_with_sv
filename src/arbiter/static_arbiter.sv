// static_arbitration
module static_arbiter #(
    parameter N = 4
)(
    arbiter.DUT_ports arb_ports
);
    int i;

    always_ff @(posedge arb_ports.clk or negedge arb_ports.rstN)
        if (!arb_ports.rstN)
            arb_ports.grants <= '0;
        else begin
            arb_ports.grants <= '0;
            for (i = 0; i < N; i++) begin
                if (arb_ports.requests[i]) begin
                    arb_ports.grants[i] <= '1;
                    break;
                end
            end
        end

endmodule

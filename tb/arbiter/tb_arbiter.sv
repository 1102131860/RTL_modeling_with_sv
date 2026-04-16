// arbiter testbench
// use program to make test sampling isolation
// use automatic to dynamic generate testbenches like routines in C
// don't need $finish or $exit, as it will end when fetching end of initial/final
program automatic tb_arbiter #(
    parameter N = 4
)(
    arbiter.TEST_ports arb_ports
);
    logic [0:N-1]  requests[], exp_grants[];
    int cnt_match, cnt_dismatch;

    task automatic test(input logic [0:N-1] requests, exp_grants);
        // apply stimulus immediately
        // ##0 equal to no @(arb_ports.cb) delays; If the clock was not just asserted,
        // the signal is driven at the next active edge of the clock.
        // only works as a prefix to a drive of a signal in clocking block
        // must use nonblocking assignment <=
        ##0 arb_ports.cb.requests <= requests;
        $display("@%0t: Drove req=%4b", $time, requests);
        
        // Wait for 1 cycle to ensure output data is valid, use negedge
        @(negedge arb_ports.clk)
            a1: assert (arb_ports.grants == exp_grants)
            else
                $error("@%0t: Error: grant(%4b) != expected grants(%4b)", $time, arb_ports.cb.grants, exp_grants);
        
        // Update statistics
        if (arb_ports.grants == exp_grants) begin
            $display("@%0t: Match: grant == expected grants(%4b)", $time, exp_grants);
            cnt_match++;
        end else
            cnt_dismatch++;
    endtask

    initial begin
        // These two lines just allow visibility of signals in the simulation
        // Starts recording, in the VPD file, the transition times and values for the nets and registers
        $vcdpluson;
        // Records value changes and times for memories and multidimensional arrays
        $vcdplusmemon;

        requests = '{4'b0000, 4'b0010, 4'b0110, 4'b1110, 4'b1111};
        exp_grants = '{4'b0000, 4'b0010, 4'b0100, 4'b0010, 4'b0001};

        $display("@%0t: Start Simulation", $time);
        ##0 arb_ports.cb.rstN <= '0;
        ##1 arb_ports.cb.rstN <= '1;
        $display("@%0t: Reset Finished and Begin Working", $time);
        foreach (requests[i])
            test(requests[i], exp_grants[i]);
        $display("@%0t: Finish Simulation", $time);
    end

    final begin
        int total_cases = cnt_match + cnt_dismatch;
        $display("========================Summary========================");
        $display("%0d cases were tested; Matched %0d cases; DisMatch %0d cases", total_cases, cnt_match, cnt_dismatch);
        $display("=======================================================");
    end

endprogram

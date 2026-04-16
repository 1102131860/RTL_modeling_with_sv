module posedge_detector
(
    input  logic clk, rstN,
    input  logic signal;
    output logic out
);
    ////////////////////////////////////////////
    // Mearly FSM implementation
    ////////////////////////////////////////////
    typedef enum logic {S0, S1} states_t;
    states_t cstate, nstate;

    always_ff @(posedge clk or negedge rstN)
        if (!rstN)
            cstate <= S0;
        else
            cstate <= nstate;

    always_comb begin
        nstate = cstate;
        out = '0;
        case (cstate)
            S0 : begin
                nstate = (signal == 1'b1) ? S1 : S0;            // (signal == 1'b0) for negedge_detector
                out = (signal == 1'b1);
            end
            S1 : begin
                nstate = (signal == 1'b1) ? S1 : S0;            // (signal == 1'b0) for negedge_detector
                out = '0;
            end
        endcase
    end
    
    /////////////////////////////////////////////
    // Delayed Register Implementation
    ////////////////////////////////////////////
    // logic delay_signal;

    // always_ff @(posedge clk or negedge rstN)
    //     if (!rstN) begin
    //         out <= '0;
    //         delay_signal <= '0;
    //     end
    //     else begin
    //         out <= (signal & ~delay_signal);                    // (~signal & delay_signal) for negedge_detector
    //         delay_signal <= signal;
    //     end

endmodule

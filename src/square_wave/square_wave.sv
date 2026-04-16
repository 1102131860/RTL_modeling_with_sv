module square_wave
# (
    parameter N = 4,
    on_time = 5,                        // duty cycle on is 5 cycles
    off_time = 3                        // duty cycle off is 3 cycles
)
(
    input  logic clk, rstN,
    output logic s_wave
);
    
    //////////////////////////////////////////////////////////
    // FSM: Moore Style
    /////////////////////////////////////////////////////////
    typedef enum logic {S0, S1} states_t;
    states_t cstate, nstate;

    logic[N-1:0] cycle_counter;

    always_ff @(posedge clk or negedge rstN)
        if (!rstN)
            cycle_counter <= '0;
        else
            cycle_counter <= (cstate == nstate) ? cycle_counter + 1 : '0 ;

    always_ff @(posedge clk or negede rstN)
        if (!rstN)
            cstate <= S0;
        else
            cstate <= nstate;

    always_comb begin
        nstate = cstate;
        s_wave = 0;
        case (cstate)
            S0 : begin
                nstate = (cycle_counter < off_time - 1) ? S0 : S1;
                s_wave = '0;
            end 
            S1 : begin
                nstate = (cycle_counter < on_time - 1) ? S1 : S0;
                s_wave = '1;
            end
        endcase
    end

    //////////////////////////////////////////////////////////////
    // Another method: using unified timer and one state register
    //////////////////////////////////////////////////////////////
    // logic[N-1:0] timer;
    // logic state;

    // always_ff @(posedge clk or negede rstN)
    //     if (!rstN)
    //         timer <= '0;
    //     else
    //         timer <= (timer < on_time + off_time - 1) ? timer + 1 : '0;
    
    // always_ff @(posedge clk or negede rstN)
    //     if (!rstN) begin
    //         s_wave <= 1'b0;
    //         state <= 1'b0;
    //     end
    //     else begin
    //         s_wave <= state;
    //         state <= (timer >= off_time - 1);
    //     end       

endmodule

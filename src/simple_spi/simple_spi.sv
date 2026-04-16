// a simplified N-bit Serial-to-Parallel Interface (SPI)

module simple_spi
    import definitions_pkg::*;
    #(parameter N = DATA_WIDTH)
(
    input  logic        serial_in, clk, rstN,
    output logic        data_rdy,
    output logic[N-1:0] data
);

    // Internal control signals
    logic shift_en, cntr_rstN;
    // the Decrement Counter
    logic[$clog2(N)-1:0] downcount;
    // Internal State Variables
    states_t state, next_state;
    
    ///////////////////////////////////////////////////////////////
    // 4-state State Machine with asynchronous active-low reset
    //////////////////////////////////////////////////////////////

    // Current State Logic -- sequential logic
    always_ff @(posedge clk or negedge rstN)
        if (!rstN)
            state <= RESET;
        else
            state <= next_state;

    // Next State logic and FSM outputs -- combination logic (Moore FSM)
    always_comb
        // one-hot-0 encoding
        unique case (state)
            RESET: begin
                next_state = WAITE;
                {shift_en, cntr_rstN, data_rdy} = 3'b000;
            end
            WAITE: begin
                next_state = (serial_in == '0) ? LOAD : WAITE;
                {shift_en, cntr_rstN, data_rdy} = 3'b000;
            end
            LOAD : begin
                next_state = (downcount == '0) ? READY : LOAD;
                {shift_en, cntr_rstN, data_rdy} = 3'b110;
            end
            READY: begin
                next_state = WAITE;
                {shift_en, cntr_rstN, data_rdy} = 3'b001;
            end
        endcase

        // one-hot encoding
        // unique case (1'b1)                                       // detect which bit is 1'b1
        //     state[RESET_BIT]: begin
        //         next_state = WAITE;
        //         {shift_en, cntr_rstN, data_rdy} = 3'b000;
        //     end
        //     state[WAITE_BIT]: begin
        //         next_state = (serial_in == '0) ? LOAD : WAITE;
        //         {shift_en, cntr_rstN, data_rdy} = 3'b000;
        //     end
        //     state[LOAD_BIT]: begin
        //         next_state = (downcount == '0) ? READY : LOAD;
        //         {shift_en, cntr_rstN, data_rdy} = 3'b110;
        //     end
        //     state[READY_BIT]: begin
        //         next_state = WAITE;
        //         {shift_en, cntr_rstN, data_rdy} = 3'b001;
        //     end
        //     default: 
        // endcase

    ///////////////////////////////////////////////////////////////
    // Decrement Counter with synchronous active-low reset (cntr_rstN)
    ///////////////////////////////////////////////////////////////
    always_ff @(posedge clk)
        if (!cntr_rstN)
            downcount <= '1;                // reset to full count, here N=8, so 3'b111;
        else
            downcount <= downcount - 1;     // decrement counter

    ///////////////////////////////////////////////////////////
    // Shift register with enable, asychornous active-low reset
    ///////////////////////////////////////////////////////////
    always_ff @(posedge clk or negedge rstN)
        if (!rstN)
            data <= '0;
        else if (shift_en)
            data <= {serial_in, data[N-1:1]};

endmodule

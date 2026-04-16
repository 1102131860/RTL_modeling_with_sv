//////////////////////////////////////////////////////////
// UART_tx Module Port List -- SystemVerilog-2012 style
//////////////////////////////////////////////////////////

module UART_tx
# (parameter CLKS_PER_BIT = 87)                             // $ceiling[(Frequency of clk) / (BAUD_RATE)] = 10,000,000 / 115200 = 87
(
    UART.Tx_ports       uart,                               // Interface port with modport
    // add other ports below
    input  logic        clk,                                // The internal clk of TX
    input  logic        rst                                 // reset
);

    timeunit 1ns;                                           // define the simulation time unit and precision
    timeprecision 1ps;

    // local parameter
    localparam HALF_DUTY_CLKS = CLKS_PER_BIT >> 1;          // divide by 2

    // local variables (registers)
    UART.states_t                           cstate, nstate;
    logic[$clog2(CLKS_PER_BIT)-1:0]         clk_count;      // clock counter
    logic[2:0]                              bit_index;      // sent data is 8-bit, index pointer
    logic[7:0]                              Tx_Data;        // data buffer to load and send byte
    logic                                   clk_count_ac, bit_index_ac;

    assign clk_count_ac = (clk_count < CLKS_PER_BIT - 1);
    assign bit_index_ac = (bit_index < 7);

    // Synchronously count clk to avoid latch 
    always_ff @(posedge clk)
        if (rst || cstate == IDLE)
            clk_count <= '0;
        else if (cstate inside {START, DATA, STOP})
            clk_count <= clk_count_ac ? clk_count + 1 : '0;

    // Synchronously count bit_index to avoid latch
    always_ff @(posedge clk)
        if (rst || cstate == IDLE)
            bit_index <= '0;
        else if (cstate == DATA && !clk_count_ac)
            bit_index <= bit_index_ac ? bit_index + 1 : '0;

    // Synchronously load data from input Tx_Byte
    always_ff @(posedge clk)
        if (rst || cstate == IDLE)
            Tx_Data <= '0;
        else if (cstate == START && clk_count == HALF_DUTY_CLKS)
            Tx_Data <= uart.Tx_Byte;

    // Moore FSM
    always_ff @(posedge clk)
        if (rst)
            cstate <= IDLE;
        else
            cstate <= nstate;

    always_comb begin
        {uart.Tx_Active, uart.Tx_Done} = '0;
        uart.Tx_Serial = '1;                                // assert Tx_Serial as IDLE
        nstate = cstate;
        case (cstate)
            IDLE: begin
                nstate = uart.Tx_DV ? START : IDLE;
            end
            START: begin
                uart.Tx_Active = '1;                        // indicate starting sending data
                uart.Tx_Serial = '0;                        // de-assert Tx_Serial to start sending (keeps for CLKS_PER_BIT clock)
                nstate = clk_count_ac ? START : DATA;
            end
            DATA: begin
                uart.Tx_Active = '1;                        // indicate still sending data
                uart.Tx_Serial = Tx_Data[bit_index];        // send starts from LSB (keeps for CLKS_PER_BIT cycles)
                nstate = bit_index_ac ? DATA : STOP;
            end
            STOP: begin
                // uart.Tx_Active = '0;                     // indicate not active
                // uart.Tx_Serial = '1;                     // assert Tx_Serial to stop sending (keeps for CLKS_PER_BIT clock)
                uart.Tx_Done = clk_count_ac;                // indicate finished at last clock
                nstate = clk_count_ac ? STOP : CLEAN;       // assert Tx_Done
            end
            CLEAN: begin
                // uart.Tx_Done = '0;                       // stays only for 1 clock
                nstate = IDLE;
            end
            default: nstate = IDLE;
        endcase
    end

    // Pay attention: The output signals are """Asynchrounous""", so Rx input should use Double Flop-flop to Synchronize

endmodule

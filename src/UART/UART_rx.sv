/////////////////////////////////////////////////////////
// UART_rx Module Port List -- SystemVerilog-2012 style
/////////////////////////////////////////////////////////

module UART_rx
# (parameter CLKS_PER_BIT = 87)                                     // $ceiling[(Frequency of clk) / (BAUD_RATE)] = 10,000,000 / 115200 = 87
(
    UART.Rx_ports       uart,                                       // Interface port with modport
    // add other ports below
    input  logic        clk,                                        // the internal clk of Rx
    input  logic        rst                                         // reset
);

    timeunit 1ns;                                                   // define the simulation time unit and precision
    timeprecision 1ps;

    // local parameter
    localparam HALF_DUTY_CLKS = CLKS_PER_BIT >> 1;                  // divide by 2

    // local variables (registers)
    UART.states_t                           cstate, nstate;
    logic[$clog2(CLKS_PER_BIT)-1:0]         clk_count;              // clock counter
    logic[2:0]                              bit_index;              // sent data is 8-bit, index pointer
    logic                                   clk_count_ac, bit_index_ac;
    logic                                   r_Rx_Serial_Bit, Rx_Serial_Bit; // Double Flip-flops buffer
    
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

    // Asynchronous Input Synchronizer
    // This allows it to be used in the UART RX Clock Domain.
    // (It helps remove problems caused by metastability)
    always_ff @(posedge clk)
        if (rst) begin
            r_Rx_Serial_Bit <= '0;
            Rx_Serial_Bit   <= '0;
        end else begin
            r_Rx_Serial_Bit <= uart.Rx_Serial;
            Rx_Serial_Bit   <= r_Rx_Serial_Bit;
        end

    // Moore FSM
    always_ff @(posedge clk)
        if (rst)
            cstate <= IDLE;
        else
            cstate <= nstate;
    
    always_comb begin
        uart.Rx_DV = '0;                                            // default to 0
        nstate = cstate;
        case (cstate)
            IDLE: begin
                nstate = Rx_Serial_Bit ? IDLE : START;              // start bit is 0
            end
            START: begin
                nstate = (clk_count < HALF_DUTY_CLKS) ? START :
                         (Rx_Serial_Bit ? IDLE :                    // Rx_Serial_Bit=1 violates the start bit should be 0, go back to IDLE
                         (clk_count_ac ? START :
                          DATA));
            end
            DATA: begin
                nstate = bit_index_ac ? DATA : STOP;
            end
            STOP: begin
                uart.Rx_DV = clk_count_ac;                          // indicate finished at last clock
                nstate = clk_count_ac ? STOP : CLEAN;
            end
            CLEAN: begin
                // uart.Rx_DV = '0;                                 // stays only for 1 clock
                nstate = IDLE;
            end
            default: nstate = IDLE;
        endcase
    end

    // Synchronously output data
    always_ff @(posedge clk)
        if (rst || cstate == IDLE)
            uart.Rx_Byte <= '0;
        else if (cstate == DATA && !clk_count_ac)
            uart.Rx_Byte[bit_index] <= Rx_Serial_Bit;

endmodule

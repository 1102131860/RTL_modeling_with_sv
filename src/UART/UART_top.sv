module UART_top
(
    input  logic            Tx_clk, Rx_clk, Tx_rst, Rx_rst,
    input  logic            Rx_D,                               // i_Rx_Serial
    output logic            Tx_D,                               // o_Tx_Serial
    output logic[7:0]       GPin, GPout                         // general purpose inputs/outputs
);

    timeunit 1ns;                                               // define the simulation time unit and precision
    timeprecision 1ps;

    logic                   Rx_data_ready, Tx_Done, Tx_Active;
    logic[7:0]              GPin1, GPout1;                      // buffers
    
    // Instantiate the interface uart, just like a module
    UART #(.BAUD_RATE(115200))      uart();

    // Rx instance
    // $ceiling[(Frequency of clk) / (BAUD_RATE)] = 10,000,000 / 115200 = 87                         
    UART_rx #(.CLKS_PER_BIT(87))    Rx(.uart(uart),             // use modport
                                       .clk(Rx_clk),
                                       .rst(Rx_rst)
                                    );
    assign uart.Rx_Serial   = Rx_D;                             // input
    assign Rx_data_ready    = uart.Rx_DV;                       // output
    assign GPin1            = uart.Rx_Byte;                     // output

    // Tx instance
    // $ceiling[(Frequency of clk) / (BAUD_RATE)] = 20,000,000 / 115200 = 174
    UART_tx #(.CLKS_PER_BIT(174))   Tx(.uart(uart),             // use modport
                                       .clk(Tx_clk),
                                       .rst(Tx_rst)
                                    );
    assign uart.Tx_DV       = Rx_data_ready;                    // input, handshake from Rx
    assign uart.Tx_Byte     = GPout1;                           // input
    assign Tx_D             = uart.Tx_Serial;                   // output
    assign Tx_Active        = uart.Tx_Active;                   // output
    assign Tx_Done          = uart.Tx_Done;                     // output
    
    // Synchronous loading input data of Tx from buffer
    always_ff @(posedge Tx_clk)
        if (Tx_Done)
            GPout1 <= GPin1;

    // assign data output
    assign GPout = GPout1;
    assign GPin  = GPin1;
    
endmodule

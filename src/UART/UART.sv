///////////////////////////////////////////////////////////////////////////
// UART Interface -- SystemVerilog-2012 style
///////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////////////////////////
// First, there is a start bit which is a overhead bit as it doesn't 
// carry any information. 
// It indicates the transition from the idle state to active state.
// The data line is active high in idle state and thus the start bit 
// is active low.
// Then the 8-bits are sent serially from LSB bit.
// The last bit in the frame is stop bit which is also a overhead bit. 
// The stop bit is active high and indicates that data is sent and 
// can go to the idle state.
///////////////////////////////////////////////////////////////////////////

interface UART #(
    parameter BAUD_RATE = 115200                            // 115200 bits per second
);

    logic           Tx_Serial;                              // serial date sent to Rx
    logic           Rx_Serial;                              // serial data received from Tx
    logic[7:0]      Tx_Byte;                                // the sent byte
    logic[7:0]      Rx_Byte;                                // the received byte
    logic           Tx_DV;                                  // indicate Tx to load byte and send
    logic           Rx_DV;                                  // indicate Rx to load received byte
    // These ports are only used for Rx to indicate the status
    logic           Tx_Active;                              // indicate the sending data status
    logic           Tx_Done;                                // indicate the done status

    // Define common states
    typedef enum logic[2:0] {                               // Gray Code
        IDLE    = 3'b000,                                   // Interface idle
        START   = 3'b001,                                   // Transmitting/Receiving start bit (0)
        DATA    = 3'b011,                                   // Transmitting/Receiving data bits from LSB to MSB
        STOP    = 3'b010,                                   // Transmitting/Receiving stop bit (1)
        CLEAN   = 3'b110                                    // Finish one frame
    } states_t;

    // Tx module port directions
    modport Tx_ports
    (
        input       Tx_DV, Tx_Byte,
        output      Tx_Serial, Tx_Active, Tx_Done
    );

    // Rx module port directions
    modport Rx_ports
    (
        input       Rx_Serial,
        output      Rx_DV, Rx_Byte
    );

endinterface

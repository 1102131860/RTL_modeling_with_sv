/////////////////////////////////////////////////////////////////////////////////
// MCP4922 DAC IC chip
// The serial control word is divided into two sections, viz., 12-bits for
// digital word and 4-bits reserved for configuration bits. 
// The 15th bit is to select the DAC and if it is 1, then channel B is selected.
// If the 14th bit is high, then the output is buffered. 
// The 13th bit is gain selection bit and it sets to 0 to have unit gain. 
// If the 12th bit is 1, then only the IC is in active mode.
/////////////////////////////////////////////////////////////////////////////////

module DAC
# (parameter N = 12)
(
    input  logic            clk, rst,
    input  logic            SPI_MISO,                       // SPI protocol
    input  logic[N-1:0]     data,
    output logic            done, DAC_CLR,
    output logic            SPI_MOSI, DAC_CS, SPI_SCK       // SPI protocol
);

    // Use gray code
    typedef enum logic[2:0] {
        S0 = 3'b000,
        S1 = 3'b001,
        S2 = 3'b011, 
        S3 = 3'b010,
        S4 = 3'b110,
        S5 = 3'b111,
        S6 = 3'b101,
        S7 = 3'b100
    } states_t;
    states_t cstate, nstate;

    localparam DATA_WIDTH = $clog2(N);                      // DATA_WIDTH = 4, here
    localparam SEND_WIDTH = 2**MSB;                         // SEND_WIDTH = 16, here
    logic[DATA_WIDTH:0]     bit_pos;                        // here why not use DATA_WIDTH-1, because the MSB of bit_pos is a 'convontional' bit indicating full status
    logic[SEND_WIDTH-1:0]   send;                           // send data buffer

    always_ff @(posedge clk)
        if (rst)
            cstate <= S0;
        else
            cstate <= nstate;
    
    always_comb begin
        {done, SPI_MOSI, SPI_SCK} = '0;                     // default output values
        {DAC_CLR, DAC_CS} = '1;
        // nstate = cstate;                                 // you can comment this line, as there is no case which only has if without else
        case (cstate)
            S0: begin                                       // reset status
                bit_pos = SEND_WIDTH;
                nstate = S1;
            end
            S1: begin                                       // prepare for sending data
                send = {{(SEND_WIDTH - N - 2)'{1'b0}}, 2'b11, data};    // set data to be sent, 4'b0011 is a configuration setting
                bit_pos = SEND_WIDTH;                       // pointer starts from bit 16
                nstate = S2;
            end
            S2: begin
                DAC_CS = 0;                                 // start sending
                // SPI_SCK = 0;                             // lower clock
                SPI_MOSI = send[--bit_pos];                 // sending send[15]; also set for next (bit_pos -= 1)
                nstate = S3;
            end
            S3: begin
                SPI_SCK = 1;                                // rise spi clock
                nstate = (bit_pos > 0) ? S2 : S4;           // if sends bit 0, go to S4
            end
            S4: begin
                // SPI_SCK = 0;                             // lower clock
                nstate = S5;
            end
            S5: begin
                // DAC_CS = 1;                              // end sending
                nstate = S6;
            end
            S6: begin
                done = 1;                                   // assert done signal
                nstate = S7;
            end
            S7: begin
                // done = 0;                                // de-assert done signal
                nstate = S1;                                // go back to the prepartion status
            end
        endcase
    end
    
endmodule

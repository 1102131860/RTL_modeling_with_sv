////////////////////////////////////////////////////////////////////////////////////
// MCP3008 ADC IC chip
// This ADC IC uses SPI protocol and the shift register produces output
// data serially through the pin D_OUT.
// The frequency of the CLK signal is 18 times higher than the sampling frequency.
// The control word is provided through the D_IN serially. 
// Separate states for every status on the DIN pin are defined.
// The start bit is kept high and it indicates the start of control signal. 
// (At S0, ADC_in is high)
// The next bit defines how the analog signals are acquired. 
// It is high for single-ended application and it is low for differential 
// application. (here, at S1, ADC_in is high as well)
// The next three bits are used for selecting input channels.
// A valid word is formed after receiving the output data from the ADC IC
// through D_OUT pin.
///////////////////////////////////////////////////////////////////////////////////

module ADC
# (parameter N = 10)
(
    input  logic            clk, rst, ADC_out,
    input  logic[2:0]       Is,
    output logic            conv, done, ADC_in,                         
    output logic[N-1:0]     data_out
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
    logic[4:0] count, bit_pos;                      // here, there will be 18 cycles for a sampling, so 4 is fixed

    always_ff @(posedge clk)
        if (rst)
            cstate <= S0;
        else
            cstate <= nstate;

    always_comb begin
        {conv, done, ADC_in, data_out} = '0;
        nstate = cstate;
        case (cstate)
            S0: begin                               // initial, start control sigal
                nstate = S1;
                ADC_in = '1;
            end
            S1: begin                               // initial, indicate single-ended application
                nstate = S2;
                ADC_in = '1;
            end
            S2: begin                               // initial, select channel 1
                nstate = S3;
                ADC_in = Is[0];
            end
            S3: begin                               // initial, select channel 2
                nstate = S4;
                ADC_in = Is[1];
            end
            S4: begin                               // initial, select channel 3
                nstate = S5;
                ADC_in = Is[2];
            end
            S5: begin
                if (count < 5'b01000)               // Time for sampling, t_sample
                    nstate = S5;                    // status will stay S5 for 3 clocks, as count will be [5:7]
                else begin                          // count = 8
                    nstate = S6;
                    bit_pos = 5'b10001 - count;     // bit_pos will be 17 - 8 = 9, the MSB of buffer (N = 10)
                    data_out[bit_pos] = ADC_out;    // receive data into data_out[9]
                end
            end
            S6: begin
                if (count < 5'b10001)               // continue receiving data
                    nstate = S6;
                else begin                          // count = 17
                    done = 1;
                    nstate = S7;
                end
                bit_pos = 5'b10001 - count;         // bit_pos will from [8:0], as count will be [9:17]
                data_out[bit_pos] = ADC_out;        // receive data into data_out[8:0]
            end
            S7: begin
                if (count == 5'b10010) begin        // count == 18
                    conv = 1;
                    nstate = S0;
                end
            end
        endcase
    end

    always_ff @(posedge clk)
        if (rst)
            count <= '0;
        else
            count <= (count < 5'b10010) ? count + 1 : '0;

endmodule

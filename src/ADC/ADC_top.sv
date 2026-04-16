/////////////////////////////////////////////////////////////////
// MCP3008 ADC IC chip 
// This IC is having a 10-bit ADC and 8 input channels. 
// The sampling speed is 200 ksps at VDD of 5.5 V. 
// Minimum clock frequency is 18 × fsample where fsample is the 
// sampling frequency of the ADC.
/////////////////////////////////////////////////////////////////

module ADC_top
(
    input  logic        clk, en, rst, ADC_out,
    input  logic[2:0]   Is,
    output logic        conv, done, ADC_in, ADCclk,
    output logic[9:0]   data_out
);

    logic           tc;
    logic [31:0]    out;
    logic [9:0]     data_out1;

    // Clock Division
    // input  logic            load, en, rst, clk,
    // input  logic[N-1:0]     data,
    // output logic            tc,
    // output logic[N-1:0]     out
    cnt counter(.data('0),
                .load(tc),
                .*
                );

    // ADCclk
    // 2**6 = 64; ADCclk is 1/64 of clock
    assign ADCclk = out[6];

    // ADC 
    // input  logic            clk, rst, ADC_out,
    // input  logic[2:0]       Is,
    // output logic            conv, done, ADC_in,
    // output logic[N-1:0]     data_out
    ADC adc(.clk(ADCclk),
            .data_out(data_out1),
            .*
            );

    // fdcN
    // input  logic            clk, en, rst,
    // input  logic[N-1:0]     a,
    // output logic[N-1:0]     y
    fdcN fdc10(.clk(ADCclk),
               .en(done),
               .rst('0),
               .a(data_out1),
               .y(data_out)
               );

endmodule

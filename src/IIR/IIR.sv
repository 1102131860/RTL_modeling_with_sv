module IIR 
#(
    parameter DATA_WIDTH = 16,
    parameter FEEDFORWARD_TAP = 4,
    parameter FEEDBACK_TAP = 4,
) (
    input  logic                            clk, rstN,
    input  logic signed [DATA_WIDTH-1:0]    data_in,
    output logic signed [DATA_WIDTH-1:0]    data_out,
    output logic                            valid_out
);

    parameter logic signed[DATA_WIDTH-1:0]  a[0:FEEDFORWARD_TAP-1] = '{
        -3, 11, -4, -7                                                      // Feedforward paramaters
    };
    parameter logic signed[DATA_WIDTH-1:0]  b[0:FEEDBACK_TAP-1] = '{
        1, -8, 9, 10                                                        // Feedback parameters
    };

    logic signed[DATA_WIDTH-1:0]            x_reg[0:FEEDFORWARD_TAP-1];     // x[0], x[1], ... , x[n-1]
    logic signed[DATA_WIDTH-1:0]            y_reg[0:FEEDBACK_TAP-1];        // y[0], y[1], ... , y[n-1]

    always_ff @(posedge clk or negedge rstN)
        if (rstN) begin
            for (int i = 0; i < FEEDFORWARD_TAP; i++)
                x_reg[i] <= '0;
            for (int i = 0; i < FEEDBACK_TAP; i++)
                y_reg[i] <= '0;
            data_out <= '0;
        end else begin
            // shift 
            for (int i = FEEDFORWARD_TAP - 1; i > 0; i--)
                x_reg[i] <= x_reg[i-1];
            x_reg[0] <= data_in;
            for (int i = FEEDBACK_TAP - 1; i > 0; i--)
                y_reg[i] <= y_reg[i-1];
            y_reg[0] <= data_out;

            // combinational logic
            // local variable used to store value
            logic signed[2*DATA_WIDTH-1:0] acc;                     // (16 + 16) + 4/2 = 34 bit wide (but let's firstly ignore the addition bits)
            acc = 0;
            
            // y = \sum_{i=0}^{P-1} b[i]*x[i] + \sum_{i=1}^{Q-1} a[i]*y[i-1]
            // for feedback loop, a_1 * y_0 + a_2 * y_1 + ... + a_{Q-1} * y_{Q-2}
            // a0 isn't used

            // feedforward
            for (int i = 0; i < FEEDFORWARD_TAP; i++)
                acc += x_reg[i] * b[i];
            
            // feedback
            for (int i = 1; i < FEEDBACK_TAP; i++)
                acc += y_reg[i-1] * a[i];                           // never use FEEDBACK_TAP - 1

            // synchronous output 
            data_out <= acc[DATA_WIDTH-1:0];                        // truncate
        end

endmodule

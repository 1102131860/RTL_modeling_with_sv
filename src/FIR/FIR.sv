module FIR 
#(
    parameter DATA_WIDTH = 16,
    parameter TAP        = 4
)(
    input  logic                          clk,
    input  logic                          rstN,
    input  logic signed [DATA_WIDTH-1:0]  data_in,
    output logic signed [DATA_WIDTH-1:0]  data_out
);

    // FIR parameters
    parameter logic signed [DATA_WIDTH-1:0] h[0:TAP-1] = 
        '{16'sd5, 16'sd-8, 16'sd9, 16'sd10};

    logic signed [DATA_WIDTH-1:0] x_reg[0:TAP-1];

    always_ff @(posedge clk or negedge rstN) begin
        if (!rstN) begin
            for (int i = 0; i < TAP; i++)
                x_reg[i] <= '0;
            data_out <= '0;
        end else begin
            // shift
            for (int i = TAP-1; i > 0; i--)
                x_reg[i] <= x_reg[i-1];
            x_reg[0] <= data_in;

            // combinational logic
            // accumulate
            logic signed [(2*DATA_WIDTH)-1:0] acc;
            acc = 0;
            for (int i = 0; i < TAP; i++)
                acc += x_reg[i] * h[i];

            // truncate
            data_out <= acc[DATA_WIDTH-1:0];
        end
    end

endmodule

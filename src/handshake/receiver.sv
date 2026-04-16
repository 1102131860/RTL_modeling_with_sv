module receiver #(
    parameter DATA_WIDTH = 8
) (
    input  logic                    clk_i,
    input  logic                    rstn_i,
    input  logic                    req_i,
    input  logic [DATA_WIDTH-1:0]   data_i,
    output logic                    ack_o,
    output logic [DATA_WIDTH-1:0]   data_o,
    output logic                    valid_o
);
    logic sync_req_r1, sync_req_r2;

    // Input asynchronous signal req synchronizer
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i)
            {sync_req_r1, sync_req_r2} <= 2'b00;
        else
            {sync_req_r1, sync_req_r2} <= {req_i, sync_req_r1};
    
    // Load data
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i) begin
            data_o <= '0;
            valid_o <= 1'b0;
        end
        else if (sync_req_r2) begin
            data_o <= data_i;
            valid_o <= 1'b1;
        end 
        else
            valid_o <= 1'b0;

    // Control output signal ack
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i)
            ack_o <= 1'b0;
        else
            ack_o <= sync_req_r2 ? 1'b1 : 1'b0;

endmodule

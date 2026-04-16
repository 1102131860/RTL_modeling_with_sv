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
    typedef enum logic {IDLE = 1'b0, BUSY = 1'b1} state_en_t;
    state_en_t state_r, next_state_r;
    logic sync_req_r1, sync_req_r2, req_tog_w;

    // Input asynchronous signal req synchronizer
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i)
            {sync_req_r1, sync_req_r2} <= 2'b00;
        else
            {sync_req_r1, sync_req_r2} <= {req_i, sync_req_r1};

    // Detect req edge
    assign req_tog_w = sync_req_r1 ^ sync_req_r2;

    // Finite state machine updating
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i) state_r <= IDLE;
        else         state_r <= next_state_r;

    // Finite State Machine
    always_comb begin
        case (state_r)
            IDLE: next_state_r = req_tog_w ? BUSY : IDLE;
            BUSY: next_state_r = IDLE;
            default: next_state_r = IDLE;
        endcase
    end

    // Control output signals
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i)
            {data_o, ack_o, valid_o} <= '0;
        else
            case (state_r)
                IDLE: begin
                    if (req_tog_w) begin
                        data_o  <= data_i;
                        ack_o   <= ~ack_o;
                        valid_o <= 1'b1;
                    end
                end
                // valid only for 1 cycle
                BUSY: valid_o <= 1'b0;
                default: {data_o, ack_o, valid_o} <= '0;
            endcase
            
endmodule

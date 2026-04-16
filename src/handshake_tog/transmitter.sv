module transmitter #(
    parameter DATA_WIDTH = 8
) (
    input  logic                    clk_i,
    input  logic                    rstn_i,
    input  logic                    valid_i,
    input  logic [DATA_WIDTH-1:0]   data_i,
    input  logic                    ack_i,
    output logic                    req_o,
    output logic [DATA_WIDTH-1:0]   data_o,
    output logic                    ready_o
);
    typedef enum logic {IDLE = 1'b0, BUSY = 1'b1} state_en_t;
    state_en_t state_r, next_state_r;
    logic sync_ack_r1, sync_ack_r2, ack_tog_w;

    // Input asynchronous signal ack synchronizer
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i)
            {sync_ack_r1, sync_ack_r2} <= 2'b00;
        else
            {sync_ack_r1, sync_ack_r2} <= {ack_i, sync_ack_r1};

    // Detect ack edge
    assign ack_tog_w = sync_ack_r1 ^ sync_ack_r2;

    // Finite state machine updating
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i) state_r <= IDLE;
        else         state_r <= next_state_r;

    // Finite State Machine
    always_comb begin
        case (state_r)
            IDLE:    next_state_r = valid_i   ? BUSY : IDLE;
            BUSY:    next_state_r = ack_tog_w ? IDLE : BUSY;
            default: next_state_r = IDLE; 
        endcase
    end

    // Control output signals
    always_ff @(posedge clk_i or negedge rstn_i)
        if (!rstn_i) begin
            data_o <= '0; 
            req_o <= 1'b0; ready_o <= 1'b1;
        end
        else begin
            case (state_r)
                IDLE: begin
                    if (valid_i) begin
                        data_o  <= data_i;
                        req_o   <= ~req_o;
                        ready_o <= 1'b0;
                    end 
                end
                BUSY: if (ack_tog_w) ready_o <= 1'b1;
                default: begin 
                    data_o <= '0;
                    req_o <= 1'b0; ready_o <= 1'b1;
                end
            endcase
        end

endmodule

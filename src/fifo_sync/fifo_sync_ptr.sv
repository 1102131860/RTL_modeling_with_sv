module fifo_sync_ptr #(
    parameter DEPTH = 16,
    parameter WIDTH = 8
) (
    input  logic             clk,
    input  logic             rst_n,
    input  logic             push,
    input  logic [WIDTH-1:0] data_i,
    input  logic             pop,
    output logic [WIDTH-1:0] data_o,
    output logic             empty,
    output logic             full
);
    localparam PTR_WIDTH = $clog2(DEPTH) + 1;
    logic [WIDTH-1:0] mem [0:DEPTH-1];
    logic [PTR_WIDTH-1:0] head, tail;

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) head <= '0;
        else if (push && !full) begin
            mem[head[PTR_WIDTH-2:0]] <= data_i;
            if (head[PTR_WIDTH-2:0] < DEPTH - 1) head <= head + 1'b1;
            else begin
                head[PTR_WIDTH-1] <= ~head[PTR_WIDTH-1];
                head[PTR_WIDTH-2:0] <= '0;
            end
        end

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) tail <= '0;
        else if (pop && !empty) begin
            if (tail[PTR_WIDTH-2:0] < DEPTH - 1) tail <= tail + 1'b1;
            else begin
                tail[PTR_WIDTH-1] <= ~tail[PTR_WIDTH-1];
                tail[PTR_WIDTH-2:0] <= '0;
            end
        end
    
    always_comb data_o = mem[tail[PTR_WIDTH-2:0]];

    always_comb begin
        empty  = (head == tail);
        full   = ({~head[PTR_WIDTH-1], head[PTR_WIDTH-2:0]} == tail);
    end
    
endmodule

// It's actually derived from a circular FIFO
// The four main technique to solve CDC (Clock Domain Crossing) Problem
// 1. Handshake Protocol (used in previous example)
// 2. FIFO buffer (the core of asynchronous FIFO)
// 3. Synchronizer (used in both) 
// 4. Gray code (used in this example)

module async_fifo #(
    parameter int DATA_WIDTH = 8,
    parameter int FIFO_DEPTH = 16
) (
    input  logic                    rstn_i,
    input  logic                    wr_clk_i,
    input  logic                    rd_clk_i,

    // Write Ports
    input  logic                    wr_en_i,
    input  logic [DATA_WIDTH-1:0]   wr_data_i,
    output logic                    full_o,

    // Read Ports
    input  logic                    rd_en_i,
    output logic [DATA_WIDTH-1:0]   rd_data_o,
    output logic                    empty_o
);
    // Import package
    import async_fifo_pkg::*;

    // Local parameter
    localparam int PTR_WIDTH = $clog2(FIFO_DEPTH) + 1;
    // FIFO Memory
    logic [DATA_WIDTH-1:0] mem[0:FIFO_DEPTH-1];

    // Write side pointers
    logic [PTR_WIDTH-1:0] wr_ptr_bin, wr_ptr_gray;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_syn_to_wr_r1, rd_ptr_gray_syn_to_wr_r2, rd_ptr_bin_syn_to_wr;

    // Read side pointers
    logic [PTR_WIDTH-1:0] rd_ptr_bin, rd_ptr_gray;
    logic [PTR_WIDTH-1:0] wr_ptr_gray_syn_to_rd_r1, wr_ptr_gray_syn_to_rd_r2, wr_ptr_bin_syn_to_rd;

    // Synchronizers
    always_ff @(posedge wr_clk_i or negedge rstn_i)
        if (!rstn_i)
            {rd_ptr_gray_syn_to_wr_r1, rd_ptr_gray_syn_to_wr_r2} <= '0;
        else
            {rd_ptr_gray_syn_to_wr_r1, rd_ptr_gray_syn_to_wr_r2} <= {rd_ptr_gray, rd_ptr_gray_syn_to_wr_r1};
    
    always_ff @(posedge rd_clk_i or negedge rstn_i)
        if (!rstn_i)
            {wr_ptr_gray_syn_to_rd_r1, wr_ptr_gray_syn_to_rd_r2} <= '0;
        else
            {wr_ptr_gray_syn_to_rd_r1, wr_ptr_gray_syn_to_rd_r2} <= {wr_ptr_gray, wr_ptr_gray_syn_to_rd_r1};

    // Convert binary pointers to Gray code
    assign rd_ptr_gray = bin2gray(rd_ptr_bin);
    assign wr_ptr_gray = bin2gray(wr_ptr_bin);

    // Convert synchronized Gray pointers back to binary
    assign rd_ptr_bin_syn_to_wr = gray2bin(rd_ptr_gray_syn_to_wr_r2);
    assign wr_ptr_bin_syn_to_rd = gray2bin(wr_ptr_gray_syn_to_rd_r2);

    // Write domain
    always_ff @(posedge wr_clk_i or negedge rstn_i)
        if (!rstn_i)
            wr_ptr_bin <= '0;
        else if (wr_en_i && !full_o) begin
            mem[wr_ptr_bin[PTR_WIDTH-2:0]] <= wr_data_i;
            if (wr_ptr_bin[PTR_WIDTH-2:0] == FIFO_DEPTH - 1) begin
                wr_ptr_bin[PTR_WIDTH-1] <= ~wr_ptr_bin[PTR_WIDTH-1];
                wr_ptr_bin[PTR_WIDTH-2:0] <= '0;
            end
            else
                wr_ptr_bin <= wr_ptr_bin + 1'b1;    
        end

    // Read domain
    always_ff @(posedge rd_clk_i or negedge rstn_i)
        if (!rstn_i)
            rd_ptr_bin <= '0;
        else if (rd_en_i && !empty_o)
            if (rd_ptr_bin[PTR_WIDTH-2:0] == FIFO_DEPTH - 1) begin
                rd_ptr_bin[PTR_WIDTH-1] <= ~rd_ptr_bin[PTR_WIDTH-1];
                rd_ptr_bin[PTR_WIDTH-2:0] <= '0;
            end
            else
                rd_ptr_bin <= rd_ptr_bin + 1'b1;
    
    assign rd_data_o = mem[rd_ptr_bin[PTR_WIDTH-2:0]];

    // Empty detection (in read clock domain)
    assign empty_o = (rd_ptr_bin == wr_ptr_bin_syn_to_rd);

    // Full detection (in write clock domain)
    assign full_o = (wr_ptr_bin == {~rd_ptr_bin_syn_to_wr[PTR_WIDTH-1], rd_ptr_bin_syn_to_wr[PTR_WIDTH-2:0]});

endmodule

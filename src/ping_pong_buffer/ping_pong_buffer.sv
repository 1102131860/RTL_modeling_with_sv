module ping_pong_buffer
#(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 16,
    localparam N = $clog2(DEPTH)
)(
    input  logic                  clk_w, clk_r, rstN,
    input  logic                  write_en,
    input  logic [DATA_WIDTH-1:0] data_in,
    input  logic                  read_en,
    output logic [DATA_WIDTH-1:0] data_out
);

    // double buffers
    logic [DATA_WIDTH-1:0] buffer_a[0:DEPTH-1];
    logic [DATA_WIDTH-1:0] buffer_b[0:DEPTH-1];

    // Buffer ID
    logic write_buf_sel, read_buf_sel;

    // write & read pointers
    logic [N:0] write_ptr, read_ptr;

    // handshake（need CRC synchronizer）
    logic write_buf_ready, read_buf_done;
    logic write_buf_ready_sync1, write_buf_ready_sync2;
    logic read_buf_done_sync1, read_buf_done_sync2;

    // =====================================================
    // write logic
    // =====================================================
    always_ff @(posedge clk_w or negedge rstN)
        if (!rstN) begin
            write_ptr <= 0;
            write_buf_sel <= 0;
            write_buf_ready <= 0;
        end else if (write_en && !write_buf_ready) begin
            if (write_buf_sel == 0)
                buffer_a[write_ptr[N-1:0]] <= data_in;
            else
                buffer_b[write_ptr[N-1:0]] <= data_in;
            write_ptr <= write_ptr + 1;

            // when write is done, send ready signal
            if (write_ptr == DEPTH - 1) begin
                write_buf_ready <= 1;
                write_ptr <= 0;
            end
        end else if (read_buf_done_sync2) begin         // when write_buf_ready and read_buf_done_sync2
            write_buf_ready <= 0;                       // clear ready
            write_buf_sel <= ~write_buf_sel;            // switch buffer when both sides done
        end

    // read_done synchronizer
    always_ff @(posedge clk_w or negedge rstN)
        if (!rstN)
            {read_buf_done_sync1, read_buf_done_sync2} <= 0;
        else begin
            read_buf_done_sync1 <= read_buf_done;
            read_buf_done_sync2 <= read_buf_done_sync1;
        end

    // =====================================================
    // read logic
    // =====================================================
    always_ff @(posedge clk_r or negedge rstN)
        if (!rstN) begin
            read_ptr <= 0;
            read_buf_sel <= 0;
            read_buf_done <= 0;
        end else if (write_buf_ready_sync2 && read_en) begin    // pay attention here, only when writer send the done signal, then read can start read
            if (read_buf_sel == 0)
                data_out <= buffer_a[read_ptr[N-1:0]];
            else
                data_out <= buffer_b[read_ptr[N-1:0]];

            read_ptr <= read_ptr + 1;

            // when read is done，send done signal
            if (read_ptr == DEPTH - 1) begin
                read_buf_done <= 1;
                read_ptr <= 0;
            end
        end else if (!write_buf_ready_sync2) begin              // when the writer clears the write buffer ready signal, then clear read done signal
            read_buf_done <= 0;                                 // clear done signal
            read_buf_sel <= ~read_buf_sel;                      // switch buffer after writer clears the write buffer ready signal
        end

    // write_ready synchronizer
    always_ff @(posedge clk_r or negedge rstN)
        if (!rstN)
            {write_buf_ready_sync1, write_buf_ready_sync2} <= 0;
        else begin
            write_buf_ready_sync1 <= write_buf_ready;
            write_buf_ready_sync2 <= write_buf_ready_sync1;
        end

endmodule

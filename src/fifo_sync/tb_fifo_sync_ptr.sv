module tb_fifo_sync_ptr;
    localparam CLK_PERIOD = 10;
    localparam DEPTH = 16;
    localparam WIDTH = 8;

    logic [WIDTH-1:0] data[$];

    logic clk;
    logic rst_n;
    logic push;
    logic [WIDTH-1:0] data_i;
    logic pop;
    logic [WIDTH-1:0] data_o;
    logic empty;
    logic full;
    
    fifo_sync_ptr #(.DEPTH(DEPTH), .WIDTH(WIDTH)) dut (
        .*
    );

    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    initial begin
        $fsdbDumpfile("tb_fifo_sync_ptr.fsdb");
        $fsdbDumpon;
        $fsdbDumpvars(0, tb_fifo_sync_ptr, "+mda", "+all", "+trace_process");

        reset_signals_data();

        push_data(10);
        pop_data(5);
        push_data(14);
        pop_data(10);

        reset_signals_data();

        pop_data(2);
        push_data(5);
        pop_data(6);
        push_data(10);

        $finish();
    end

    task automatic reset_signals_data();
        @(negedge clk);
        rst_n <= 1'b0;
        push  <= 1'b0;
        pop   <= 1'b0;
        data_i <= '0;        
        data.delete();
        repeat(2) @(negedge clk);
        rst_n <= 1'b1;
    endtask

    task automatic push_data(int N=1);
        bit [WIDTH-1:0] d;
        for (int i = 0; i < N; i++) begin
            std::randomize(d);
            push   <= 1'b0;
            data_i <= d;
            @(negedge clk) push <= 1'b1;
            @(negedge clk) push <= 1'b0;

            if (data.size() < DEPTH) begin
                data.push_back(d);
            end else begin
                FIFO_full_assertion: assert (full == 1'b1)
                    else $error("@%0t: FIFO is full but full signal isn't asserted as expected", $realtime);
            end
        end
    endtask

    task automatic pop_data(int N=1);
        bit [WIDTH-1:0] d;
        bit [WIDTH-1:0] d_ref;
        for (int i = 0; i < N; i++) begin
            pop <= 1'b0;
            @(negedge clk) pop <= 1'b1;
            @(posedge clk) d = data_o;
            @(negedge clk) pop <= 1'b0;

            if (data.size() > 0) begin
                d_ref = data.pop_front();
                pop_data_assertion: assert (d == d_ref)
                    else $error("@%0t: Data received dismatch! Received: %0d; Expected: %0d", $realtime, d, d_ref);
            end else begin
                FIFO_empty_assertion: assert (empty == 1'b1)
                    else $error("@%0t: FIFO is empty but empty signal isn't asserted as expected", $realtime);
            end
        end
    endtask

endmodule

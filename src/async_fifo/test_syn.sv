program test #(
    parameter int DATA_WIDTH = 8,
    parameter int FIFO_DEPTH = 16
)(
    test_if.TB tb_if
);
    // Dynamic arrays for data storage
    logic [DATA_WIDTH-1:0] data_in[], data_out[];
    logic [1000:0] testname, rand_seed = 42, num_packets = FIFO_DEPTH;
    int   returnval;

    task reset_tx();
        tb_if.cb_tx.wr_en   <= 1'b0;
        tb_if.cb_tx.wr_data <= 1'b0;
    endtask

    task reset_rx();
        tb_if.cb_rx.rd_en   <= 1'b0;
    endtask

    task reset_both();
        $display("@%0t: Reset both TX and RX", $realtime);
        tb_if.rstn <= 1'b0;
        fork
            reset_tx();
            reset_rx();
        join
        repeat (2) @tb_if.cb_rx;
        tb_if.rstn <= 1'b1;
        repeat (2) @tb_if.cb_rx;
        $display("@%0t: Reset Finished", $realtime);
    endtask

    task send_data(int delay_cycles=1, int stall_packets=data_in.size()/2, int stall_cycles=2);
        // Wait for some cycles before starting to send
        repeat (delay_cycles) @(tb_if.cb_tx);
        tb_if.cb_tx.wr_en <= 1'b1;
        foreach(data_in[i]) begin : send_loop
            // Randomize input data
            std::randomize(data_in[i]);
            // Wait until transmitter is not full
            while (tb_if.cb_tx.full !== 1'b0) @(tb_if.cb_tx);
            tb_if.cb_tx.wr_data <= data_in[i];
            $display("@%0t: Transmitter sended data %0d from idx %0d", $realtime, data_in[i], i);
            // Wait for next clock cycle
            @(tb_if.cb_tx);

            // Introduce stalls periodically
            if (i % stall_packets == stall_packets - 1) begin
                // Deassert write enable to simulate stall
                tb_if.cb_tx.wr_en <= 1'b0;
                $display("@%0t: Stalling transmitter for %0d cycles", $realtime, stall_cycles);
                repeat (stall_cycles) @(tb_if.cb_tx);
                tb_if.cb_tx.wr_en <= 1'b1;
            end
        end
        tb_if.cb_tx.wr_en <= 1'b0;
    endtask

    task check_valid(int delay_cycles=1, int stall_packets=data_out.size()/2, int stall_cycles=2);
        // Wait for some cycles before starting to read
        repeat (delay_cycles) @(tb_if.cb_rx);
        tb_if.cb_rx.rd_en <= 1'b1;
        foreach(data_out[i]) begin : check_loop
            // Wait until receiver is not empty
            while (tb_if.cb_rx.empty !== 1'b0) @(tb_if.cb_rx);
            data_out[i] = tb_if.cb_rx.rd_data;
            $display("@%0t: Receiver received data %0d at idx %0d", $realtime, data_out[i], i);
            // Immediate assertion
            data_in_tx_eq_to_data_out_rx_a: assert (data_out[i] == data_in[i])
                else $error("@%0t: Data mismatch at idx %0d: sent %0d, received %0d", $realtime, i, data_in[i], data_out[i]);
            // Wait for next clock cycle
            @(tb_if.cb_rx);

            // Introduce stalls periodically
            if (i % stall_packets == stall_packets - 1) begin
                // Deassert read enable to simulate stall
                tb_if.cb_rx.rd_en <= 1'b0;
                $display("@%0t: Stalling receiver for %0d cycles", $realtime, stall_cycles);
                repeat (stall_cycles) @(tb_if.cb_rx);
                tb_if.cb_rx.rd_en <= 1'b1;
            end
        end
        tb_if.cb_rx.rd_en <= 1'b0;
    endtask

    task run(int num_packets=FIFO_DEPTH);
        // Allocate dynamic arrays
        data_in  = new[num_packets];
        data_out = new[num_packets];

        $display("@%0t: Starting Testbench", $realtime);
        // Reset both TX and RX
        reset_both();
        // Send and check data packets
        fork : send_check_parallel
            send_data(1, 8, 8);
            check_valid(8, 8, 1);
        join
        $display("@%0t: Test completed", $realtime);
    endtask

    initial begin : test_main
        // Initialize FSDB dump
        $fsdbDumpfile("async_fifo.fsdb");
        $fsdbDumpon;
        $fsdbDumpvars(0, top, "+mda", "+all", "+trace_process");
        `ifdef SDF 
            $sdf_annotate("./async_fifo.sdf", top.dut);
        `endif

        // Required assertions for this FIFO design
        // FIFO_DEPTH must be greater than 1
        FIFO_DEPTH_greater_than_1_a: assert (FIFO_DEPTH > 1)
            else $fatal("FIFO_DEPTH (%0d) must be greater than 1", FIFO_DEPTH);

        returnval = $value$plusargs("testname=%s", testname);
        $display("@%0t: testname = %0s", $realtime, testname);
        returnval = $value$plusargs("ntb_random_seed=%d", rand_seed);
        $display("@%0t: rand_seed = %0d", $realtime, rand_seed);
        returnval = $value$plusargs("num_packets=%d", num_packets);
        $display("@%0t: num_packets = %0d", $realtime, num_packets);

        // Run the specified test
        case(testname)
            "single_packet": run(1);
            "multiple_packets": run(num_packets);
            default: run();
        endcase

        // Finish simulation
        repeat (10) @tb_if.cb_rx;
        $finish;
    end

endprogram

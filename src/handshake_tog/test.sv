program test #(
    parameter int DATA_WIDTH = 8
) (
    test_if.TB tb_if
);
    logic [DATA_WIDTH-1:0] data_in = '0, data_out = '0;
    logic [1000:0] testname, num_packets, rand_seed;
    int   returnval;

    task reset_tx();
        tb_if.cb_tx.rstn_tx <= 1'b0;
        tb_if.cb_tx.valid_tx <= 1'b0;
        tb_if.cb_tx.data_tx <= '0;
        repeat (2) @tb_if.cb_tx;
        tb_if.cb_tx.rstn_tx <= 1'b1;
        repeat (2) @tb_if.cb_tx;
    endtask

    task reset_rx();
        tb_if.cb_rx.rstn_rx <= 1'b0;
        repeat (2) @tb_if.cb_rx;
        tb_if.cb_rx.rstn_rx <= 1'b1;
        repeat (2) @tb_if.cb_rx;
    endtask

    task reset_both();
        $display("@%0t: Reset both TX and RX", $realtime);
        fork
            reset_tx();
            reset_rx();
        join
        $display("@%0t: Reset Finished", $realtime);
    endtask

    task send_data();
        // Randomize input data
        std::randomize(data_in);
        // Wait for transmitter ready signal at every nedge of clk_tx
        @(tb_if.cb_tx iff tb_if.cb_tx.ready_tx); // do @(tb_if.cb_tx); while (!tb_if.cb_tx.ready_tx);
        tb_if.cb_tx.valid_tx <= 1'b1;
        tb_if.cb_tx.data_tx <= data_in;
        // Wait for one clock cycle
        @tb_if.cb_tx;
        tb_if.cb_tx.valid_tx <= 1'b0;
        tb_if.cb_tx.data_tx <= '0;
        $display("@%0t: Send %0d to transmitter", $realtime, data_in);
    endtask

    task check_valid();
        // Wait for receiver valid signal is high
        @(tb_if.cb_rx.valid_rx);
        data_out = tb_if.data_rx;
        $display("@%0t: Receive %0d from receiver", $realtime, data_out);
        ////////////////////////////////////
        // Immediate assertion
        ////////////////////////////////////
        data_in_tx_eq_to_data_out_rx_a: assert (data_out == data_in)
            else   $error("@%0t: Data mismatch: sent %0d, received %0d", $realtime, data_in, data_out);
    endtask

    task run(input int num_packets=5);
        $display("@%0t: Starting Testbench", $realtime);
        // Reset both TX and RX
        reset_both();
        // Send and check data packets
        for (int i = 0; i < num_packets; i++) begin
            $display("@%0t: Send Packet %0d", $realtime, i + 1);
            send_data();
            check_valid();
        end
        $display("@%0t: Test completed", $realtime);
    endtask

    initial begin
        $fsdbDumpfile("handshake.fsdb");
        $fsdbDumpon;
        $fsdbDumpvars(0, top, "+mda", "+all", "+trace_process");

        returnval = $value$plusargs("testname=%s", testname);
        $display("@%0t: testname = %0s", $realtime, testname);
        returnval = $value$plusargs("ntb_random_seed=%d", rand_seed);
        $display("@%0t: rand_seed = %0d", $realtime, rand_seed);
        returnval = $value$plusargs("num_packets=%d", num_packets);
        if (!returnval && testname == "multiple_packets")
            num_packets = 5;
        $display("@%0t: num_packets = %0d", $realtime, num_packets);

        // Run the specified test
        case(testname)
            "single_packet": run(1);
            "multiple_packets": run(num_packets);
            default: run();
        endcase

        // Finish simulation
        repeat (10) @tb_if.cb_rx;
        // $finish;
    end

endprogram

program test #(
    parameter int DATA_WIDTH = 8
) (
    test_if.TB tb_if
);
    logic [DATA_WIDTH-1:0] data_in = '0, data_out = '0;

    task reset_tx();
        tb_if.cb_tx.rstn_tx <= 1'b0;
        tb_if.cb_tx.en_tx <= 1'b0;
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
        @tb_if.cb_tx;
        // Send data
        tb_if.cb_tx.en_tx <= 1'b1;
        tb_if.cb_tx.data_tx <= data_in;
        @tb_if.cb_tx;
        tb_if.cb_tx.en_tx <= 1'b0;
        tb_if.cb_tx.data_tx <= '0;
        $display("@%0t: Send %0d to transmitter", $realtime, data_in);
    endtask

    task check_valid();
        // Wait for valid signal
        @(tb_if.cb_rx.valid_rx);
        data_out = tb_if.data_rx;
        $display("@%0t: Receive %0d from receiver", $realtime, data_out);
        ////////////////////////////////////
        // Immediate assertion
        ////////////////////////////////////
        data_in_tx_eq_to_data_out_rx_a: assert (data_out == data_in)
            else   $error("@%0t: Data mismatch: sent %0d, received %0d", $realtime, data_in, data_out);
    endtask

    initial begin
        $fsdbDumpfile("handshake.fsdb");
        $fsdbDumpon;
        $fsdbDumpvars(0, top, "+mda", "+all", "+trace_process");

        $display("@%0t: Starting Testbench", $realtime);
        // Apply resets
        reset_both();
        // Send data
        send_data();
        // Check receiving valid data
        check_valid();
        // Finish simulation
        repeat (10) @tb_if.cb_rx;
        $display("@%0t: Test completed", $realtime);
        // $finish;
    end

endprogram

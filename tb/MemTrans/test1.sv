program automatic test1;
    import my_package::*;

    initial begin
        MemTrans mt_array[];
        mt_array = new[5];
        generator(mt_array);
        parallel_run(mt_array);

        $display("Shallow copy vs. Deep copy");
        // Shallow copy
        mt_array[3] = new mt_array[4];
        mt_array[3].address = 4'b1111;                          // it won't change mt_array[4].address
        mt_array[3].stats.startT = 100000;                      // it will change mt_array[4].stats.startT as well
        $display("mt_array[3]: address: %4b, start time: %0t", mt_array[3].address, mt_array[3].stats.startT);
        $display("mt_array[4]: address: %4b, start time: %0t", mt_array[4].address, mt_array[4].stats.startT);
        // Deep copy
        mt_array[1] = mt_array[2].copy();
        mt_array[1].address = 4'b0000;                          // it won't change mt_array[2].address
        mt_array[1].stats.startT = 900000;                      // it won't change mt_array[2].stats.startT neither
        $display("mt_array[1]: address: %4b, start time: %0t", mt_array[1].address, mt_array[1].stats.startT);
        $display("mt_array[2]: address: %4b, start time: %0t", mt_array[2].address, mt_array[2].stats.startT);
    end

    task automatic generator(ref MemTrans mt_array[]);          // must be ref, as create new objects
        foreach(mt_array[i]) begin
            mt_array[i] = new(i, i+1);
            $write("mt_array[%0d]: ", i);
            transmit(mt_array[i]);
        end
    endtask

    task automatic transmit(input MemTrans mt);
        mt.print_all();
    endtask

    task automatic parallel_run(input MemTrans mt_array[]);
        foreach(mt_array[i]) begin
            fork begin
                mt_array[i].stats.start();
                repeat (i) #10;
                mt_array[i].stats.stop();
                $display("mt_array[%0d]: start time: %0t, period: %0t", i, mt_array[i].stats.startT, mt_array[i].stats.how_long);
            end join
        end
    endtask

endprogram

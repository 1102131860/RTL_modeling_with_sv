// program automatic blocking_edge_of_an_event;
//     event e1, e2;

//     initial begin
//         $display("@%0t: 1: before trigger", $time);
//         // trigger event e1
//         -> e1;
//         // wait the edge of event e2
//         @e2 $display("@%0t: 1: after trigger", $time);
//     end

//     initial begin
//         $display("@%0t: 2: before trigger", $time);
//         // trigger event e1
//         -> e2;
//         // wait the edge of event e1
//         @e1 $display("@%0t: 2: after trigger", $time);                      // the second thread locks up
//     end                                                                     // because it missed the first event, as it's a zero width pulse

// endprogram



// program automatic waiting_for_an_event_trigger;
//     event e1, e2;

//     initial begin
//         $display("@%0t: 1: before trigger", $time);
//         // trigger event e1
//         -> e1;
//         // wait the edge of event e2
//         wait(e2.triggered) $display("@%0t: 1: after trigger", $time);
//     end

//     initial begin
//         $display("@%0t: 2: before trigger", $time);
//         // trigger event e1
//         -> e2;
//         // wait the edge of event e1
//         wait(e1.triggered) $display("@%0t: 2: after trigger", $time);       // the second thread locks up
//     end                                                                     // because it missed the first event, as it's a zero width pulse

// endprogram



program automatic passing_an_event_into_a_constructor;
    class Generator;
        event done;                                                             // it's a handle not a object
        function new(input event done);                                         // no need to set as read, as done is a handle
            this.done = done;
        endfunction

        task automatic run();
            fork
                begin
                    $display("@%0t: Create transactions", $time);
                    #($urandom_range(10,50)) ->done;                            // Tell the test Create transactions are done
                end
            join_none                                                           // not block
        endtask
    endclass //Generator

    parameter N_GENERATORS = 10;
    event gen_done[N_GENERATORS];
    Generator gen[N_GENERATORS];
    int done_count;                                                         // you can even put this as a static variable into Generator Class

    initial begin
        foreach (gen[i]) begin
            gen[i] = new(gen_done[i]);                                      // Create N generators
            gen[i].run();                                                   // Start them running
        end

        // Wait for all gen to finish by waiting for each event
        foreach (gen[i])
            fork
                automatic int k = i;
                begin
                    wait(gen_done[k].triggered) $display("@%0t: Create transactions are done", $time);
                    // Actually, there should be a semaphore (mutex) here to protect multiple writes at done_count
                    // done_count_sem.get(1);
                    done_count++;   
                    // done_count_sem.put(1);
                end
            join_none

        // wait fork to finish all join_none dispatched/spawned threads
        // wait fork;
        // $display("All done");
        wait (done_count == N_GENERATORS) $display("All done");
    end

endprogram

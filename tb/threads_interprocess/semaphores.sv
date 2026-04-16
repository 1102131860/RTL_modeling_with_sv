// There are three basic operations for a semaphore
// You create a semaphore with one or more keys using the new method
// get one or more keys with the blocking task get()
// and return one or more keys with put()
// If you want to try to get a semaphore, but not block
// use the try_get() function
// If keys are available, try_get() obtains them and return 1
// If there are not sufficient keys, it just returns 0

program automatic semaphore_test;
    parameter participants = 10;
    semaphore sem;                                              // Create a semaphore
    event finished;                                             // use event to pass message
    int remaining = participants;
    
    initial begin
        sem = new(3);                                           // allocate with 2 key, compare with 1 key
        for (int i = 0; i < participants; i++) begin
            automatic int k = i;
            fork
                sendTrans(k);
            join_none                                           // spwan the threads
        end
        @finished $display("@%0t, All threads finishes", $time);
    end

    task automatic sendTrans(input int id);
        // get lock
        sem.get(1);
        // Add random delay to mimic non-zero working time
        #($urandom_range(1, 5)) 
            $display("@%0t, thread %0d, drive Signals onto bus", $time, id);                             
        // decrement the remaining and trigger event
        if (--remaining == 0)                                   
            ->finished;
        // release lock
        sem.put(1);
    endtask

endprogram

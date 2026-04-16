parameter TIME_OUT = 1000;

// program automatic disable_threads;
//     task automatic check_trans(input string tr);
//         fork                                                        // spawn this checking task from main thread
//             begin
//                 // Wait for response, or some maximum delay
//                 fork : timeout_block
//                     #($urandom_range(950,1100)) 
//                         $display("@%0t: data match %s", $time, tr);
//                     #TIME_OUT
//                         $display("@%0t: Error: timeout", $time);
//                 join_any
//                 disable timeout_block;
//             end
//         join                                                        // indeed, join_none to spwan thread, don't block
//     endtask

//     initial begin
//         check_trans("tr0");                                         // thread 0
//         fork                                                        // thread 1
//             begin : threads_inner
//                 check_trans("tr1");                                 // thread 2
//                 check_trans("tr2");                                 // thread 3
//             end

//             // Stop threads 2 & 3, but leave 0 alone
//             #(TIME_OUT) disable threads_inner;                      // thread 5 will terminate threads_inner
//         join
//     end

// endprogram



program automatic disable_tasks;
    task automatic wait_for_time_out(input int id);
        if (id == 0)
            fork
                begin
                    #2 $display("@%0t: disable wait_for_time_out", $time);  // 2 < TIME_OUT, other threads using wait_for_time_out will be stopped
                    disable wait_for_time_out;
                end
            join_none

        fork : just_a_little
            begin
                $display("@%0t: %m: %0d entering thread", $time, id);
                #TIME_OUT $display("@%0t: %m, %0d done", $time, id);
            end
        join_none
    endtask

    initial begin
        wait_for_time_out(0);                                       // Spawn thread 0
        wait_for_time_out(1);                                       // Spawn thread 1
        wait_for_time_out(2);                                       // Spawn thread 2
        #(TIME_OUT*2) $display("@%0t: All done", $time);            // wait_for_time_out has been stopped be thread 0, and thread 1 and thread 2 will never finish
    end

endprogram

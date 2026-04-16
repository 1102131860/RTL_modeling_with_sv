// program automatic fork_join;
//     initial begin
//         $display("@%0t: start fork ... join example", $time);                   // event 1: 0
//         #10 $display("@%0t: sequential after #10", $time);                      // event 2: 10
//         fork
//             $display("@%0t: parallel starts", $time);                           // event 3: 10
//             #50 $display("@%0t: parallel after #50", $time);                    // event 4: 60
//             #10 $display("@%0t: parallel after #10", $time);                    // event 5: 20
//             begin
//                #30 $display("@%0t: sequential after #30", $time);               // event 6: 40
//                #10 $display("@%0t: sequential after #10", $time);               // event 7: 50
//             end
//         join
//         $display("@%0t: after join", $time);                                    // event 8: 60
//         #80 $display("@%0t: finish after $80", $time);                          // event 9: 140
//     end

// endprogram



// // Spawning Threads with fork...join_none
// program automatic fork_join_none;
//     initial begin
//         $display("@%0t: start fork ... join example", $time);                   // event 1: 0
//         #10 $display("@%0t: sequential after #10", $time);                      // event 2: 10 (1)
//         fork
//             $display("@%0t: parallel starts", $time);                           // event 3: 10 (3)
//             #50 $display("@%0t: parallel after #50", $time);                    // event 4: 60
//             #10 $display("@%0t: parallel after #10", $time);                    // event 5: 20
//             begin
//                #30 $display("@%0t: sequential after #30", $time);               // event 6: 40
//                #10 $display("@%0t: sequential after #10", $time);               // event 7: 50
//             end
//         join_none                                                               // join_none
//         $display("@%0t: after join", $time);                                    // event 8: 10 (2)
//         #80 $display("@%0t: finish after $80", $time);                          // event 9: 90
    
//         // Now wait for the above threads to complete (for join_none)
//         wait fork;                                                              // waiting for all Spawned Threads
//     end

// endprogram



// Synchronizing Threads with fork...join_any
program automatic fork_join_any;
    initial begin
        $display("@%0t: start fork ... join example", $time);                   // event 1: 0
        #10 $display("@%0t: sequential after #10", $time);                      // event 2: 10 (1)
        fork
            $display("@%0t: parallel starts", $time);                           // event 3: 10 (2)
            #50 $display("@%0t: parallel after #50", $time);                    // event 4: 60
            #10 $display("@%0t: parallel after #10", $time);                    // event 5: 20
            begin
               #30 $display("@%0t: sequential after #30", $time);               // event 6: 40
               #10 $display("@%0t: sequential after #10", $time);               // event 7: 50
            end
        join_any                                                                // join_any
        $display("@%0t: after join", $time);                                    // event 8: 10 (3)
        #80 $display("@%0t: finish after $80", $time);                          // event 9: 90
    end

endprogram

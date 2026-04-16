// program automatic exercise_3;
//     event e1, e2;

//     task automatic trigger(event local_event, input time wait_time);
//         #wait_time ->local_event;
//     endtask //automatic

//     initial begin
//         fork
//             trigger(e1, 10);
//             begin
//                 wait(e1.triggered)
//                 $display("%0t: e1 triggered", $time);
//             end
//         join
//     end

//     initial begin
//         fork
//             trigger(e2, 20);
//             begin
//                 wait(e2.triggered)
//                 $display("%0t: e2 triggered", $time);
//             end
//         join
//     end

// endprogram



// program automatic exercise_4;
//     semaphore sem;

//     task automatic wait10();
//         bit success;
//         // 10 tries
//         for (int i = 0; i < 10; i++) begin
//             // wait for 10ns and the check for 1 semaphore key
//             #10 success = (sem.try_get(1) != 0);
//             if (success) begin
//                $display("@%0t: %0d gets the semaphore key", $time, i);
//                return;
//             end
//         end
//         $display("@%0t: Failed to get the key after 10 treies", $time);
//     endtask

//     initial begin
//         fork
//             begin
//                 sem = new(1);
//                 sem.get(1);
//                 #45 sem.put(2);
//             end
//             wait10();    
//         join
//     end

// endprogram



program automatic exercise_5;
    mailbox #(int) mbx;
    int value;
    initial begin
        mbx = new(1);
        $display("mbx.num()=%0d", mbx.num());
        $display("mbx.try_get= %0d", mbx.try_get(value));
        mbx.put(2);
        $display("mbx.try_put= %0d", mbx.try_put(value));
        $display("mbx.num()=%0d", mbx.num());
        mbx.peek(value);
        $display("value=%0d", value);
    end
endprogram



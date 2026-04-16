module queue_method;
    int j = 1, 
        q2[$] = {3, 4},             // Queue literals do not use '{}
        q[$] = {0, 2, 3};           // {0, 2, 3}

    initial begin
        q.insert(1, j);             // {0, 1, 2, 3} Insert j at index 1
        q.delete(1);                // {0, 2, 3}    Delete element at index 1

        q.push_front(6);            // {6, 0, 2, 3} Insert at front
        j = q.pop_back();           // {6, 0 , 2}   j = 3
        q.push_back(8);             // {6, 0, 2, 8} Insert at back
        j = q.pop_front();          // {0, 2, 8}    j = 6
        
        // Print the entire queue
        foreach (q[i])
            $display("%0d", q[i]);
        // Or you can use %p to print an array, structures, class with the %p format specifier
        $display("%p", q);
        
        q.delete();                 // {} Delete queue
    end
endmodule

module queue_method_2;
    // using symbol $
    int j = 1, 
        q2[$] = {3, 4},             // Queue literals do not use '{}
        q[$] = {0, 2, 5};           // {0, 2, 5}

    initial begin
        q = {q[0], j, q[1:$]};      // {0, 1, 2, 5}     Insert 1 before 2
        q = {q[0:2], q2, q[3:$]};   // {0, 1, 2, 3, 4, 5} Insert queue in q
        q = {q[0], q[2:$]};         // {0, 2, 3, 4, 5}  Delete elem. #1

        // Those operations are fast
        q = {6, q};                 // {6, 0, 2, 3, 4, 5} Insert at front

        j = q[$];                   // j = 5            pop_back
        q = q[0:$-1];               // {6, 0, 2, 3, 4}  equivalent

        q = {q, 8};                 // {6, 0, 2, 3, 4, 8} Insert at back

        j = q[0];                   // j = 6            pop_front
        q = q[1:$];                 // {0, 2, 3, 4, 8}  equivalent

        q = {};                     // {}               Delete contents
    end
    
endmodule

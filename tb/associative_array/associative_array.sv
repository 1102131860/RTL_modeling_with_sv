module declaring_initializing_associative_array;
    // Declaring, initializing, and using assocative arrays
    // byte is 8-bit
    byte assoc[byte], idx = 1;
    initial begin
        // Initialize widely scattered values
        do begin
            assoc[idx] = idx;
            idx = idx << 1;
        end while (idx != 0);

        // Step through all index values with foreach
        foreach (assoc[i])
            $display("assoc[%h] = %h", i, assoc[i]);

        // Step through all index with values with functions
        // Need to check the first index exists or not 
        if (assoc.first(idx))
            do
                $display("assoc[%h] = %h", idx, assoc[idx]);
            // check whether the next idx exits or not && idx = assoc.next()
            while (assoc.next(idx));

        // Find and delete the first element
        void'(assoc.first(idx));
        void'(assoc.delete(idx));
        $display("The array now has %0d elements", assoc.num());
    end
endmodule

module associative_array_with_a_string_index;
    // Using an associative array with a string index
    // Input file contains:
    // 42   min_address
    // 1492 max_address

    // key := string, value := int
    // default value of min_address, max_address, i and file are all 0 
    int switch[string], min_address, max_address, i, file;
    initial begin
        string s;
        file = $fopen("switch.txt", "r");
        while (!$feof(file)) begin
            $fscanf(file, "%d %s", i, s);
            // add (s, i) into associative array 
            switch[s] = i;
        end
        $fclose(file);

        // Get the min address
        // If string not found, use default value of 0 for int array
        min_address = switch["min_address"];

        // Get the max address
        // Use 1000 if max_address doesn't exit
        // exits() checks whether key exists in associate array
        if (switch.exists("max_address"))
            max_address = switch["max_address"];
        else
            max_address = 1000;

        // Print all switches
        foreach (switch[s])
            $display("switch['%s']=%0d", s, switch[s]);

    end
endmodule


module pick_random_element_from_an_associative_array;
    // Declare and initialize associative array with 7 elements
    int aa[int] = '{0:1, 5:2, 10:4, 15:8, 20:16, 25:32, 30:64};
    // default values are all 0
    int idx, element, count;

    // pick one element from [0:6]
    element = $urandom_range(aa.size() - 1);
    foreach (aa[i])
        // check the index of key(i) is equal to element or not
        // you can never use key(i) to compare with element
        if (count++ == element) begin
            idx = i;
            break;
        end

    // element is the 'index'
    $display("element#%0d aa[%0d] = %0d", element, idx, aa[idx]); 
    
endmodule

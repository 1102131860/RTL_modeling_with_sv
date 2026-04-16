class UniqueArray;
    
    class RandcRange;
        // must be randc which indicates it won't duplicate until a round
        randc bit [15:0] value;
        int max_value;
        constraint c_max_value {value < max_value[15:0];}

        function new(input int max_value = 10);
            this.max_value = max_value;
        endfunction
    endclass //RandcRange
    
    int max_array_size, max_value;
    rand bit [15:0] ua[];
    constraint c_size {ua.size() inside {[1:max_array_size]};}

    function new (input int max_array_size = 2, max_value = 2);
        this.max_array_size = max_array_size;
        // If max_value is smaller than max array size,
        // array could have duplicate, so adjust max_value
        // assert(max_value >= max_array_size)
        this.max_value = max_value < max_array_size ? max_array_size : max_value;
    endfunction

    // Array a[] allocated in randomize(), fill w/unique vals
    // post_randomize() is a built-in class function
    // override here
    // + 1 to generate the value in [1:ua.size()]
    function void post_randomize();
        RandcRange rr;
        // rr = new(max_value);
        // rr = new(max_array_size);
        rr = new(ua.size());
        foreach(ua[i]) begin
            `SV_RAND_CHECK(rr.randomize());
            ua[i] = rr.value + 16'd1;
        end
    endfunction

    function void display();
        // max_array_size should be less than 1000
        $write("Size: %3d: ", ua.size());
        // max_value should be less than 10000
        foreach(ua[i])
            $write("%4d", ua[i]);
        $display("");
    endfunction

endclass //UniqueArray

class RandArray;
    
    class RandStuff;
        rand bit [31:0] value;
    endclass //RandStuff    

    static int unsigned MAX_SIZE = 10;
    // Don't forget rand!
    rand RandStuff array[];
    constraint c {array.size() inside {[1:MAX_SIZE]};}

    function new();
        // Allocate maximum size
        array = new[MAX_SIZE];
        foreach (array[i])
            array[i] = new();
    endfunction

endclass //RandArray

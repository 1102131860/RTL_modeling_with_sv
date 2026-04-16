class PrintUtilities;
    function void print_4(input string name, input logic [3:0] val_4bits);
        $display("%0t: %s = %h", $time, name, val_4bits);
    endfunction

    function void print_8(input string name, input logic [7:0] val_8bits);
        $display("%0t: %s = %h", $time, name, val_8bits);
    endfunction

endclass //PrintUtilities

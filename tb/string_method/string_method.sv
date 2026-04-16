module string_methods;
    string s;

    initial begin
        s = "IEEE";
        $display(s.getc(0));                        // Display: 73, ASCII value of 'I', or you can use $display("%c", s.getc(0)) to print 'I'
        $display(s.tolower());                      // Display: ieee

        s.putc(s.len()-1, "-");                     // change ' ' -> '-'
        s = {s, "1800"};                            // "IEEE-1800"

        $display(s.substr(2, 5));                   // EE-1, the index of 5 is included

        // Create temporary string, note format
        my_log($sformatf("%s %5d", s, 42));         // $sformatf(), like sprintf() in C, $psprintf is same with $sformatf in systemverilog
    end

    function automatic void my_log(string message);
        // Print a message to a log
        $display("@%0t: %s", $time, message);
    endfunction
    
endmodule

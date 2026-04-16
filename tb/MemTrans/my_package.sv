package automatic my_package;
    class Statistics;
        time startT, how_long;
        static int ntrans = 0;
        static time total_elpased_time = 0;
        extern function void start();
        extern function void stop();
        extern function Statistics copy();
    endclass //Statistics

    class PrintUtilities;
        extern function void print_4(input string name, input logic [3:0] val_4bits);
        extern function void print_8(input string name, input logic [7:0] val_8bits);
    endclass //PrintUtilities

    class MemTrans;
        logic [7:0] data_in;
        logic [3:0] address;
        static logic [3:0] last_address = '0;
        PrintUtilities print_util;
        Statistics stats;
        extern function new(input logic [7:0] in_data_in = '0, input logic [3:0] in_address = '0);
        extern function void print();
        extern static function void print_last_address();
        extern function void print_all();
        extern function MemTrans copy();
    endclass //MemTrans

    // Statistics
    function void Statistics::start();
        startT = $time;
    endfunction

    function void Statistics::stop();
        how_long = $time - startT;
        ntrans++;
        total_elpased_time += how_long;
    endfunction

    function Statistics Statistics::copy();
        Statistics new_sta;
        new_sta = new();
        new_sta.startT = startT;
        new_sta.how_long = how_long;
        return new_sta;
    endfunction

    // PrintUtilities
    function void PrintUtilities::print_4(input string name, input logic [3:0] val_4bits);
        $display("%0t: %s = %h", $time, name, val_4bits);
    endfunction

    function void PrintUtilities::print_8(input string name, input logic [7:0] val_8bits);
        $display("%0t: %s = %h", $time, name, val_8bits);
    endfunction

    // MemTrans
    function MemTrans::new(input logic [7:0] in_data_in = '0, input logic [3:0] in_address = '0);
        data_in = in_data_in;
        address = in_address;
        last_address = in_address;
        print_util = new();
        stats = new();
    endfunction

    function void MemTrans::print();
        $display("data_in: %8b, address: %4b", data_in, address);
    endfunction

    static function void MemTrans::print_last_address();
        $display("Last address: %4b", MemTrans::last_address);
    endfunction

    function void MemTrans::print_all();
        print_util.print_8("data_in", data_in);
        print_util.print_4("address", address);
    endfunction

    function MemTrans MemTrans::copy();
        MemTrans new_mt;
        new_mt = new();
        new_mt.data_in = data_in;
        new_mt.address = address;
        new_mt.print_util = new();
        new_mt.stats = stats.copy();
        return new_mt;
    endfunction

endpackage

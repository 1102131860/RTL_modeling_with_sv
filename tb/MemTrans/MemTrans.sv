// Avoid macro undefined in compilation
typedef class PrintUtilities;
typedef class Statistics;

class MemTrans;
    logic [7:0] data_in;
    logic [3:0] address;
    static logic [3:0] last_address = '0;
    PrintUtilities print_util;
    Statistics stats;

    function new(input logic [7:0] in_data_in = '0, input logic [3:0] in_address = '0);
        data_in = in_data_in;
        address = in_address;
        last_address = in_address;
        print_util = new();
    endfunction

    function void print();
        $display("data_in: %8b, address: %4b", data_in, address);
    endfunction

    static function void print_last_address();
        $display("Last address: %4b", MemTrans::last_address);
    endfunction

    function void print_all();
        print_util.print_8("data_in", data_in);
        print_util.print_4("address", address);
    endfunction

    function MemTrans copy();
        MemTrans new_mt;
        new_mt = new();
        new_mt.data_in = data_in;
        new_mt.address = address;
        new_mt.print_util = new();
        new_mt.stats = stats.copy();
        return new_mt;
    endfunction

endclass //MemTrans

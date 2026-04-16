// Optionally, a function return type can declared as void
// Void functions do not return a value, and cannot be used as an expression
// like other functions. A void function is called as a statement, instead of as an expression

package void_function;
    
    typedef struct {
        logic[31:0] data;
        logic[ 3:0] check;
        logic       valid;
    } packet_t;

    function automatic void set_packet_f (input logic[31:0] in, output packet_t out);   // automatic; void; output
        out.data = in;
        for (int i = 0; i <= 7; i++)
            out.check[i] = ^in[(8*i)+:8];
        out.valid = 1;
    endfunction

endpackage

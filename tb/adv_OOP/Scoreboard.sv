`ifndef SCOREBOARD_SV
`define SCOREBOARD_SV

`include "inheritance.sv"

class Scoreboard;
    Transaction scb[$];                                      // Store expected transactions in queue
    // Actually you can add some transform functions, to compare the expected and actual values

    function void save_expected(input Transaction tr);
        // because the transaction is expected_tr.src = actual_tr.src
        // so directly push the tr into the expected transactions
        scb.push_back(tr); 
    endfunction

    function void compare_actual(input Transaction tr);
        int q[$];

        q = scb.find_index(x) with (x.src == tr.src);   // x.src == tr.src is a compare condition
        case (q.size())
            0: $display("No match found");
            1: scb.delete(q[0]);
            default: $display("Error, multiple matches found!");
        endcase
    endfunction

endclass //Scoreboard

`endif
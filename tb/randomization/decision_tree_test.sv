program automatic decision_tree_test;
    // initial begin
    //     bit [15:0] len;

    //     randcase
    //         1: len = $urandom_range(0, 2);  // 10%: 0, 1, or 2
    //         8: len = $urandom_range(3, 5);  // 80%: 3, 4, or 5
    //         1: len = $urandom_range(6, 7);  // 10%: 6 or 7
    //     endcase

    //     $display("len=%0d", len);
    // end

    int unsigned probabilities[string] = '{
        // brust r/w probabilities
        "one_write_wt"  : 1,
        "one_read_wt"   : 3,
        "seq_write_wt"  : 2,
        "seq_read_wt"   : 4,
        // write probabilities
        "mem_write_wt"  : 7,
        "io_write_wt"   : 2,
        "cfg_write_wt"  : 0,
        // read probabilities
        "mem_read_wt"   : 8,
        "io_read_wt"    : 3,
        "cfg_read_wt"   : 1
    }; 

    initial begin
        for (int i = 0; i < 10; i++) begin
            $display("=============Iteration %0d=============", i);
            randcase
                probabilities["one_write_wt"]:  do_one_write();
                probabilities["one_read_wt"]:   do_one_read();
                probabilities["seq_write_wt"]:  do_seq_write();
                probabilities["seq_read_wt"]:   do_seq_read();
            endcase
        end
    end

    // Level 2
    task automatic do_one_write();
        randcase
            probabilities["mem_write_wt"]:  $display("do mem write once");
            probabilities["io_write_wt"]:   $display("do io write once");
            probabilities["cfg_write_wt"]:  $display("do cfg write once");
        endcase
    endtask

    task automatic do_one_read();
        randcase
            probabilities["mem_read_wt"]:   $display("do mem read once");
            probabilities["io_read_wt"]:    $display("do io read once");
            probabilities["cfg_read_wt"]:   $display("do cfg read once");
        endcase
    endtask

    task automatic do_seq_write();
        randcase
            probabilities["mem_write_wt"]:  $display("do mem write burstly");
            probabilities["io_write_wt"]:   $display("do io write burstly");
            probabilities["cfg_write_wt"]:  $display("do cfg write burstly");
        endcase
    endtask
    
    task automatic do_seq_read();
        randcase
            probabilities["mem_read_wt"]:   $display("do mem read burstly");
            probabilities["io_read_wt"]:    $display("do io read burstly");
            probabilities["cfg_read_wt"]:   $display("do cfg read burstly");
        endcase
    endtask

endprogram

class Exercise1;
    rand bit [7:0] data;
    rand bit [3:0] address;
    constraint c_addr {
        address inside {[3:4]};
    }

endclass //Exercise1

class Exercise2;
    rand bit [7:0] data;
    rand bit [3:0] address;
    constraint c {
        data == 5;
        address dist {
            0       :/ 1,                                       // :=
            [1:14]  :/ 8,
            15      :/ 1
        };
    }
endclass //Exercise2

class MemTrans;
    rand bit rw;                                                // read if rw = 0, write if rw = 1
    rand bit [7:0] data_in;
    rand bit [3:0] address;
    constraint c_addr {
        !rw -> address inside {[0:7]};                          // the read transaction address is [0:7]
    }
endclass //MemTrans

class Graphics;
    class Pixel;
        rand bit p;
        constraint c_p {
            p dist {
                0 := 1,                                         // white (0): 20%
                1 := 4                                          // black (1): 80%
            };
        }
    endclass //Pixel

    int unsigned width;
    int unsigned height;
    rand Pixel g[][];                                           // make array g 'rand' to call randomize()

    function new(input int unsigned width = 10, height = 10);
        this.width = width;
        this.height = height;

        g = new[height];                                        // allocate height
        for (int i = 0; i < height; i++) begin
            g[i] = new[width];                                  // allocate width
            for (int j = 0; j < width; j++) begin
                g[i][j] = new();                                // construct pixel
            end
        end
    endfunction

    function void print();
        for (int i = 0; i < height; i++) begin
            for (int j = 0; j < width; j++) begin
                $write("%b", g[i][j].p);
            end
            $write("\n");
        end
    endfunction

    function void report();
        int white_cnt, black_cnt, sum;
        real percentage;
        for (int i = 0; i < height; i++) begin
            for (int j = 0; j < width; j++) begin
                if (g[i][j].p)
                    black_cnt++;
                else
                    white_cnt++;
            end
        end
        sum = white_cnt + black_cnt;
        if (sum != 0)
            percentage = (white_cnt / real'(sum) * 100);
        $display("%2d white pixels, %2d black pixels, white accounts for %.2f%%", white_cnt, black_cnt, percentage);
    endfunction

endclass //Graphics

class StimData;
    rand int array[];
    // use .size() to constraint the array size
    constraint c_size {
        array.size() inside {[1:1000]};
    }
endclass //StimData

package my_package;
    typedef enum logic {READ, WRITE} rw;

    class Transaction;
        rand rw new_rw;
        rand bit [31:0] new_addr, data;
        rw old_rw;
        bit [31:0] old_addr;
        constraint c_rw {
            old_rw == new_rw -> new_addr != old_addr;               // back-to-back transactions of the same type
                                                                    // do not have the same address
        }

        // avoid initial X/Z hasn't been defined
        function new(input rw in_rw = READ, input bit [31:0] in_addr = 32'd0);
            old_rw   = in_rw;
            old_addr = in_addr;
        endfunction

        // override built-in post_randomsize() to constraint
        function void post_randomize();
            old_rw = new_rw;
            old_addr = new_addr;
        endfunction

        function void print_all();
            $display("addr = %0d, data = %0d, rw = %s", new_addr, data, new_rw.name());
        endfunction

    endclass //Transaction

endpackage

class RandTransaction;
    class Transaction;
        typedef enum logic {READ, WRITE} rw_t;
        rand rw_t rw;
        rand bit [31:0] addr, data;
    endclass //Transaction

    rand Transaction trans_array[];
    constraint rw_c {
        foreach(trans_array[i]) 
            if ((i > 0) && (trans_array[i].rw == trans_array[i-1].rw))
                trans_array[i].addr != trans_array[i-1].addr;
    }

    function new(input int array_size = 20);
        trans_array = new[array_size];                                  // don't forget to allocate
        foreach(trans_array[i])
            trans_array[i] = new();                                     // don't forget to initialize element
    endfunction

    function void print_all();
        foreach(trans_array[i])
            $display("addr = %0d, data = %0d, rw = %s", trans_array[i].addr, trans_array[i].data, trans_array[i].rw.name());
    endfunction

endclass //RandTransaction


program automatic exercise_test;
    import my_package::*;

    Exercise1 ex1;
    Exercise2 ex2;
    int count[3], maxx[$];
    MemTrans mt;
    Graphics graph;
    StimData sd;
    Transaction ts;
    RandTransaction rts;

    initial begin
        for (int i = 0; i < 20; i++) begin
            $display("=============Iteration %0d=============", i);
            randcase
                1 : begin
                    ex1 = new();
                    `SV_RAND_CHECK(ex1.randomize());
                    $display("Ex1: data: %0h, address: %0h", ex1.data, ex1.address);
                end
                1 : begin
                    ex2 = new();
                    `SV_RAND_CHECK(ex2.randomize());
                    $display("Ex2: data: %0h, address: %0h", ex2.data, ex2.address);
                end
            endcase
        end

        
        ex2 = new();
        repeat(1000) begin                                  // randomizes 1000 times
            `SV_RAND_CHECK(ex2.randomize());
            case (ex2.address) inside 
                4'd0:           count[0]++;
                [4'd1:4'd14]:   count[1]++;
                4'd15:          count[2]++;
            endcase
        end
        maxx = count.max();                                 // Get largest value in count

        // Print histgram of count
        foreach(count[i]) begin
            $write("count[%0d]=%3d ", i, count[i]);
            repeat (count[i]*40/maxx[0]) $write("=");
            $display("");
        end


        mt = new();
        repeat (10) begin
            `SV_RAND_CHECK(mt.randomize());
            $display("rw: %1b, data_in: %8b, address: %4b", mt.rw, mt.data_in, mt.address);
        end

        mt.c_addr.constraint_mode(0);
        $display("After turn off the above constraint:");
        repeat (10) begin
            `SV_RAND_CHECK(mt.randomize() with {
                !rw -> address inside {[8:15]};
            });
            $display("rw: %1b, data_in: %8b, address: %4b", mt.rw, mt.data_in, mt.address);
        end

        graph = new();
        `SV_RAND_CHECK(graph.randomize());
        graph.print();
        graph.report();

        
        repeat(20) begin
            sd = new();
            `SV_RAND_CHECK(sd.randomize());
            $display("Array size: %3d", sd.array.size());
        end


        repeat(20) begin
            ts = new();
            `SV_RAND_CHECK(ts.randomize());
            ts.print_all();
        end


        rts = new();
        `SV_RAND_CHECK(rts.randomize());
        rts.print_all();

    end

endprogram

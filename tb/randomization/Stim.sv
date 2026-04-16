class Stim;
    const bit [31:0] CONGEST_ADDR = 42;                         // const bit [7:0] vals[] = '{1,2,3,5,8}; 
    typedef enum bit [1:0] {READ, WRITE, CONTORL} stim_e;
    randc stim_e kind;
    rand bit [31:0] len, src, dst;
    rand bit congestion_test;

    constraint c_stim {                                         // boolean expersion
        len < 1000;
        len > 0;
        if (congestion_test) {
            dst inside {[CONGEST_ADDR-10:CONGEST_ADDR+10]};
            src == CONGEST_ADDR;                                // not = 
        } else
            src inside {0, [2:10], [100:107]};                  // c inside {[lo:hi]} => ! (c inside {[lo:hi]})
    }

endclass
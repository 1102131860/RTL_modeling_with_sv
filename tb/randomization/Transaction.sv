class Transaction;
    rand bit [1:0] src, dst;
    // dist operator allows you create weighted distributions so that
    // some values are chosen more often than others
    // The weights 
    constraint c_dist {
        src dist {0:= 40, [1:3]:=60};
        // namely, represents
        // src = 0, weight = 40/220;
        // src = 1, weight = 60/220;
        // src = 2, weight = 60/220;
        // src = 4, weight = 60/220;
        // weight is not a primitive in systemverilog

        dst dist {0:/40, [1:3]:/60};
        // dst = 0, weight = 40/100
        // dst = 1, weight = 20/100
        // dst = 2, weight = 20/100
        // dst = 3, weight = 20/100
    }

endclass //Transaction

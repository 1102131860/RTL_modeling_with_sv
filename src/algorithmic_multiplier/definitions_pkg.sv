package definitions_pkg;
    // Russian Peasant Multiplication Algorithm
    function automatic [7:0] multiply_f ([7:0] a, b);
        multiply_f = 0;
        for (int i = 0; i <= 3; i++) begin
            if (b == 0) 
                continue;                   // all done, finish looping
            else begin
                if (b & 1)                  // if b still has set bits (0000_1110, 0000_0010, 0000_0001), the result should always be true, i.e, when b != 0
                    multiply_f += a;        // function name is a var
                a <<= 1;                    // multiply by 2 by shifting left 1 time
                b >>= 1;                    // divide by 2 by shifting right 1 time
            end
        end
    endfunction

endpackage

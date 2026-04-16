// Pass Cover Group Arguments by Value
program automatic test;

    class Transaction;
        bit [2:0] dst;                      // Values: 0:7
    endclass //Transaction

    Transaction tr;

    covergroup CovDst39 (int mid);
        coverpoint tr.dst {
            bins lo = {[0:mid-1]};
            bins hi = {[mid:$]};
        }
    endgroup

    CovDst39 cp;

    initial begin
        cp = new(5);                        // lo = 0:4, hi = 5:7
        //...
    end

endprogram

// Pass Cover Group Arguments by Reference
bit [2:0] dst_a, dst_b;
// pass dst with ref
covergroup CovDst40 (ref bit [2:0] dst, input int mid);
    coverpoint dst {
        bins lo = {[0:mid-1]};
        bins hi = {[mid:$]};
    }
endgroup

CovDst40 cpa, cpb;

initial begin
    cpa = new(dst_a, 4);                    // dst_a, lo=0:3, hi=4:7
    cpb = new(dst_b, 2);                    // dst_b, lo=0:1, hi=2:7
end


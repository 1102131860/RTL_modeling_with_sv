
// Naming the cover Point Bins

// samples a 4-bit variable, kind, that has 16 possible values
// The first bin is called zero and counts the number of times
// that kind is 0 when sampled
// The next four values, 1-3 and 5, are all grouped into a single
// bin, lo.
// The upper eight values, 8-15, are kept in separate bins, hi_8,
// hi_9, hi_a, hi_b, hi_c, hi_d, hi_e, and hi_f
// $ in the hi bin expression is used as shorthand notation for
// the largest value for the sampled variable
// Lastly, misc holds all values that were not previously chosen.
// i.e., 4, 6, and 7
// pay attention, default will not show in coverage report
covergroup CovKind18;
    coverpoint p.kind {
        bins zero = {0};                // 1 bin for kind == 0
        bins lo   = {[1:3], 5};         // 1 bin for values 1:3, 5
        bins hi   = {[8:$]};            // 8 separate bins: 8 ... 15
        bins misc = default;            // 1 bin for rest, does not count
    }                                   // No semicolon
endgroup

int i;
covergroup range_cover;
    coverpoint i {
        bins neg = {[$:-1]};            // Negative values, from 32'h8000_0000
        bins zero = {0};                // Zero
        bins pos = {[1:$]};             // Positive values, to 32'h7FFF_FFFF
    }
endgroup

/****************Conditional Coverage*****************/
// Conditional coverage -- disable during test
covergroup CovDst21;
    // Don't gather coverage when rst==1
    // only gather coverage when rst==0
    coverpoint tr.dst iff (!bus_if.rst);
endgroup

// Using stop and start functions
initial begin
    CovDst22 ck = new();                // Instantiate cover group

    // Reset sequence stops collection of coverage data
    #1 ck.stop();
    bus_if.rst = '1;

    #100 bus_if.rst = '0;           // End of reset
    ck.start();
    // ...
end

// Functional coverage for an enumerated type
// SystemVerilog creates a bin for each value
typedef enum bit [2:0] {INIT, DECODE, IDLE} fsmstate_e;
fsmstate_e pstate, nstate;              // declare typed variables
covergroup CovFsm23;
    coverpoint pstate;
endgroup

/*********************Transaction Coverage*******************/
// You can specify state transitions for a cover point
// In this way, you can tell not only what interesting values
// were seen but also the sequences
// For example, you can check if dst ever went from 0 to 1, 2, or 3
covergroup CovDst25;
    coverpoint tr.dst {
        bins t1 = (0 => 1), (0 => 2), (0 => 3);             // (0 => 1, 2, 3)
        bins t2 = (1, 2 => 3, 4);                           // (1 => 3), (1 => 4), (2 => 3), (2 => 4)
        // you can specify transitions of any length
        // Note that you have to sample once for each state in the transition
        bins t3 = (0 => 1 => 2);                            // need to sample 3 times
        bins t4 = (0 => 1 => 1 => 2);                       // need to sample 4 times
        bins t5 = (0 => 1[*3] => 2);                        // stay 1 for 3 times before transferring to 2
        bins t6 = (0 => 1[*3:5] => 2);                      // stay 1 for 3, 4, or 5 times before transferring to 2
    }
endgroup

// Wildcard States and Transitions
// You use the wildcard keyword to create multiple states and transitions
bit [2:0] dst;
covergroup CovDst26;
    coverpoint tr.dst {
        wildcard bins even = {3'b??0};                      // don't forget the wildcard
        wildcard bins old  = {3'b??1};
    }
endgroup

// Ignoring Values
// if a 3-bit variable may be used and never get the upper two values
// you can explicitly define the bins or use ignore_bins to omit the high 2 values
covergroup CovDst27;
    coverpoint tr.dst {                                     // still 6 bins
        ignore_bins hi = {6, 7};                            // Ignore upper 2 bins
    }
endgroup

covergroup CovDst28;
    coverpoint tr.dst {
        option.auto_bin_max = 4;                            // now only 4 bins
        ignore_bins hi = {6, 7};                            // Ignore upper 2 values
    }
endgroup

// Illegal Bins
// Use this to catch states that were missed by the test's error tasking
// will cause an error if they are seen
covergroup CovDst29;
    coverpoint tr.dst {
        illegal_bins hi = {6, 7};                           // Give error if seen
    }
endgroup

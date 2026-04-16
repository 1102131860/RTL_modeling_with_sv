// Basic cross coverage
class Transaction;
    rand bit [3:0] kind;
    rand bit [2:0] dst;
endclass //Transaction

program automatic test;
    Transaction tr;

    covergroup CovDst30;
        kind: coverpoint tr.kind;               // Create cover point kind
        dst:  coverpoint tr.dst;                // Create cover point dst
        // 2**4 * 2**3 = 128
        cross kind, dst;                        // Cross kind and dst (use the labels)
    endgroup
endprogram

// With cross coverage, you specify the cover point with binsof and set of values
// with intersect so that a single ignore_bins construct can sweep out many individual bins
covergroup CovDstKind34;
    dst: coverpoint tr.dst {
        bins dst[] = {[0:$]};
    }
    kind: coverpoint tr.kind {
        bins zero = {0};                        // 1 bin for kind==0
        bins lo   = {[1:3]};                    // 1 bins for values 1:3
        bins hi[] = {[8:$]};                    // 8 separate bins
        bins misc = default;                    // 1 bin for reset, does not count
    }
    // cross kind, dst;
    cross kind, dst {
        ignore_bins hi = binsof(dst) intersect {7}; // single variable ignoring
        ignore_bins md = binsof(dst) intersect {0} &&
                         binsof(kind) intersect {[9:11]}; // multiple variables ignoring
        ignore_bins lo = binsof(kind.lo);       // ignore the specific bin called lo, the ignore_bins is also called lo
    }
endgroup

// Specifying cross coverage weight
covergroup CovDst35;
    dst: coverpoint tr.dst {
        bins dst[] = {[0:$]};
        type_option.weight = 0;                 // Don't count towards total
    }
    kind: coverpoint tr.kind {
        bins zero = {0};                        // 1 bin for kind==0
        bins lo   = {[1:3]};                    // 1 bins for values 1:3
        bins hi[] = {[8:$]};                    // 8 separate bins
        // bins misc = default;                    // 1 bin for reset, does not count
        type_option.weight = 5;                 // Count in total
    }
    // cross kind, dst;
    cross kind, dst {
        type_option.weight = 10;                // Give cross extra weight
    }
endgroup


/***************Below examples are equal**************/
program automatic test;
    class Sample;
        rand bit a, b;
    endclass //Sample

    Sample sam;

    // Cross coverage with bin names
    // if you already have bins defined for the individual cover points 
    // and want to use them to build the cross coverage bins.
    covergroup CrossBinNames;
        a: coverpoint sam.a {
            bins a0 = {0};
            bins a1 = {1};
            option.weight = 0;             // Don't count this coverpoint
        }
        b: coverpoint sam.b {
            bins b0 = {0};
            bins b1 = {1};
            option.weight = 0;             // Don't count this coverpoint
        }
        ab: cross a, b {
            bins a0b0 = binsof(a.a0) && binsof(b.b0);
            bins a1b0 = binsof(a.a1) && binsof(b.b0);
            bins b1   = binsof(b.b1);
        }
    endgroup

    // Cross coverage with binsof
    // if you need to build cross coverage bins but have no pre-defined cover point bins
    covergroup CrossBinsofIntersect;
        a: coverpoint sam.a {
            option.weight = 0;
        }
        b: coverpoint sam.b {
            option.weight = 0;
        }
        ab: cross a, b {
            bins a0b0 = binsof(a) intersect {0} &&
                        binsof(b) intersect {0};
            bins a1b0 = binsof(a) intersect {1} &&
                        binsof(b) intersect {0};
            bins b1   = binsof(b) intersect {1};
        }
    endgroup

    // Mimicking cross coverage with concatenation
    // if you want the tersest format.
    covergroup CrossManual;
        ab: coverpoint {sam.a, sam.b} {     // Concatenate sam.a and sam.b
            bins a0b0 = {2'b00};
            bins a1b0 = {2'b10};
            wildcard bins b1 = {2'b?1};
        }
    endgroup

endprogram

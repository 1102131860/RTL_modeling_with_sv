// Pre-Instance Coverage
// It keeps track of coverage for each instance, and has a unique comment string
// with the hierarchical path to the cover group instance
// The per-instance option can only be given in the cover group, not in the cover
// point or cross point
covergroup CoverLength(ref bit [2:0] len);
    coverpoint len;
    option.per_instance = 1;
endgroup

// Cover Group Comment
// You can add a commecnt into coverage reports to make them easier to analyze
// if you have a cover group that is only instantiate once, use the type_option
covergroup CovDst42;
    type_option.comment = "Section 3.2.14 Dst port numbers";        // type-level defaults, you set in the declaration and apply to all instances
    coverpoint tr.dst;
    option.goal = 95;                                               // Set for partial coverage
endgroup

// if you have multiple instances, you can give each a separate comment
covergroup CovDst43(int lo, hi, string comment);
    option.comment = comment;                                       // you can set/read them per covergroup/coverpoint/cross instance
    option.per_instance = 1;
    coverpoint tr.dst {
        bins range = {[lo:hi]};
    }
endgroup

CovDst43 cd_lo = new(0, 3, "Low dst numbers");
CovDst43 cd_hi = new(4, 7, "Hight dst numbers");

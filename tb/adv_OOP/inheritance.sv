`ifndef INHERITANCE_SV
`define INHERITANCE_SV

`include "include.svh"
`include "abstract_class_pure_virtual_method.sv"

// Basic Transaction
class Transaction extends BaseTr;
    rand bit [31:0] src, dst, data[8];                      // Random variables
    bit [31:0] csm;                                         // check sum, calculated variable

    // Don't need to call super.new() in new()

    virtual function void calc_sum();
        csm = src ^ dst ^ data.xor;                         // data.xor = ^data; return a 32-bit result
    endfunction

    virtual function bit compare(input BaseTr to);
        Transaction tr;
        `SV_CAST_CHECK($cast(tr, to));
        return ((this.src == tr.src) &&
                (this.dst == tr.dst) &&
                (this.csm == tr.csm) &&
                (this.data == this.data));
    endfunction

    virtual function void display(input string prefix="");
        $display("%sTr: src=%h, dst=%h, csm=%h, data=%p", prefix, src, dst, csm, data);
    endfunction

    // input handle is okay, you can directly change the object the handle points to
    virtual function BaseTr copy(input BaseTr to=null);
        Transaction cp;
        if (to == null)
            cp = new();
        else
            `SV_CAST_CHECK($cast(cp, to));                  // up-cast is allowed, when input to is actually a BadTr
        cp.src = this.src;
        cp.dst = this.dst;
        cp.data = this.data;
        cp.csm = this.csm;
        return cp;
    endfunction
endclass //Transaction


// inject error check sum
// Blueprint Pattern (or Decorator Pattern)
class BadTr extends Transaction;
    // In addition to src, dst, data, csm
    rand bit bad_csm;

    // @Override
    function void calc_sum();
        super.calc_sum();                                   // Compute good csm
        if (bad_csm)                                        // Corrupt the csm bits
            csm = ~csm;
    endfunction

    // @Override
    function bit compare(input BaseTr to);
        BadTr tr;
        `SV_CAST_CHECK($cast(tr, to));
        return ((this.bad_csm == tr.bad_csm) && super.compare(to));
    endfunction

    // @Override
    function void display(input string prefix="");
        $write("%sBadTr: bad_csm=%b, ", prefix, bad_csm);
        super.display();                                    // call the base class's method
    endfunction

    // @Override
    // Must has the same signature with copy with returned BaseTr
    function BaseTr copy(input BaseTr to=null);
        BadTr bad;                                          // Declare as BadTr object
        if (to == null)
            bad = new();
        else
            `SV_CAST_CHECK($cast(bad, to));
        super.copy(bad);                                    // Copy base data fields
        bad.bad_csm = this.bad_csm;                         // Copy extended fields
        return bad;                                         // allow base handle points to a derived class object (but you may need to cast to refer its attributes)
    endfunction
endclass //BadTr extends Transaction


// Add constraints to original transaction
// Decorator Pattern (or Blue Pattern)
// If you define a constraint in an extended class with the same name as the one
// in the base class, the extended constraint replaces the base one
class Nearby extends Transaction;
    constraint c_nearby {
        dst inside {[src-100:src+100]};
    }

    // @Override
    // Must has the same signature with copy with returned BaseTr
    function BaseTr copy(input BaseTr to=null);
        Nearby nearby;
        if (to == null)
            nearby = new();
        else
            `SV_CAST_CHECK($cast(nearby, to));
        super.copy(nearby);                                 // Copy base data fields
        return nearby;                                      // allow base handle points to a derived class object (but you may need to cast to refer its attributes)
    endfunction
endclass

`endif
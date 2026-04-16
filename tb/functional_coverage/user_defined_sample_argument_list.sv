/***************Cover group with a trigger********************/
// The advantage of using an event over calling the sample method
// directly is that you may be able to use an existing event as one
// triggered by an assertion
event trans_ready;

covergroup CovDst9 @(trans_ready);
    len: coverpoint (ifc.cb.dst + ifc.cb.data)  // Measure coverage
        {bins len[] = {[0:127]};}               // use user-defined bins to achieve practical 100% coverage, 127 bins, 1 bin has 1 value
endgroup



// If your cover group is defined outside of a class, you can pass
// variables through sample method by defining your own argument list
// Now you can sample variables from anywhere in the testbench

/***************cover group with function sample*************/
// covergroup NAME with function sample([arguments])
//    coverpoint argument1;
//    ...
// endgroup
covergroup CovDst8 with function sample(bit [2:0] dst, bit hs);
    // option.auto_bin_max = 2;                 // Affects both dst & hs
    coverpoint dst {option.auto_bin_max = 2;}   // set the total number of bin = 2, i.e., each bin has four values coverage
    coverpoint hs;                              // High speed mode
endgroup

class Transactor;
    rand bit high_speed;
    CovDst8 covdst;                             // handle
    mailbox mbx;

    function new();
        covdst = new();                         // Instantiate group
        mbx = new();
    endfunction

    task run();
        forever begin
            mbx.get(tr);                        // Get next transaction
            ifc.cb.dst  <= tr.dst;              // Send into DUT
            ifc.cb.data <= tr.data;
            covdst.sample(tr.dst, high_speed);  // Gather coverage
        end
    endtask
endclass
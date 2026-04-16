`ifndef CALLBACK_SV
`define CALLBACK_SV

`include "inheritance.sv"
`include "Scoreboard.sv"

// Base driver callback, a virtual class
// Driver_cbs can be the handle pointing to its base classes
virtual class Driver_cbs;
    // this is not a pure virtual function, just a virtual function
    virtual task pre_tx(ref Transaction tr, ref bit drop);
        // By default, callback does nothing
    endtask

    virtual task post_tx(ref Transaction tr);
        // By default, callback does nothing
    endtask
endclass


// Test using a callback for error injection
class Driver_cbs_drop extends Driver_cbs;
    // Override
    virtual task pre_tx(ref Transaction tr, ref bit drop);
        // Randomly drop 1 out of every 100 transcations
        drop = ($urandom_range(0,99) == 0);
    endtask
endclass //Driver_cbs_drop


// Connecting to the Scoreboard with a Callback
class Driver_cbs_scoreboard extends Driver_cbs;
    Scoreboard scb;

    // Override
    virtual task pre_tx(ref Transaction tr, ref bit drop);
        // Put transcation in the scoreboard
        scb.save_expected(tr);
    endtask

    function new(input Scoreboard scb);
        this.scb = scb;
    endfunction
endclass //Driver_cbs_scoreboard

`endif

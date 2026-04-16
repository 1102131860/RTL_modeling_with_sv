`define SV_RAND_CHECK(r) \
    do begin \
        if (!(r)) begin \
            $display("%s:%0d: Randomization failed \"%s\"", \
                    `__FILE__, `__LINE__, `"r`"); \
            $finish; \
        end \
    end while (0)

class Transaction;
    rand bit [31:0] data;
    rand bit [ 2:0] dst;             // used to test the coverage group, so only pick 8 possible addresses
endclass //Transaction

// Sampling Using a Callback
virtual class Driver_cbs; // Driver callbacks
    // a virtual method not pure virtual
    // use to inject an error, e.g., change the attributes of Transaction
    virtual task pre_tx(ref Transaction tr, ref bit drop);
        // By default, callback does nothing
    endtask

    // use to collect the function converage or something like that
    virtual task post_tx(ref Transaction tr);
        // By default, callback does nothing
    endtask
endclass

// Driver_cbs_drop
class Driver_cbs_drop extends Driver_cbs;
    // @Override
    virtual task pre_tx(ref Transaction tr, ref bit drop);
        // Randomly drop 1 out of every 100 transactions
        drop = ($urandom_range(0, 99) == 0);
    endtask
endclass

/*******************sampling through a callback**************/
class Driver_cbs_coverage extends Driver_cbs;
    Transaction tr;

    covergroup CovDst7;                         // the cover group is defined in a class, it is known as an embedded covergroup
        coverpoint tr.dst;
    endgroup

    function new();
        CovDst7 = new();                        // don't make a separate name when you construct it, just use the original cover group name
    endfunction

    // @Override
    virtual task post_tx(ref Transaction tr);
        this.tr = tr;                           // handle points to the tr needs to sample
        CovDst7.sample();                       // Sample coverage values
    endtask;
endclass //Driver_cbs_coverage extends Driver_cbs

// Actual driver class used to control sending transactions
class Driver;
    Driver_cbs cbs[$];                          // Queue of callback objects, default is {}, don't need to instantiate
    mailbox agt2drv;
    // mailboxes like agt2drv

    function new();
        agt2drv = new();
    endfunction

    task run();
        bit drop;
        Transaction tr;

        forever begin
            drop = 0;
            agt2drv.get(tr);                    // Agent to driver mailbox
            foreach (cbs[i])
                cbs[i].pre_tx(tr, drop);
            if (drop)
                continue;
            $display("transmit(tr)");           // actual work
            foreach (cbs[i])
                cbs[i].post_tx(tr);
        end
    endtask
endclass //Dirver

// Generate differents transactions according to the input commands
class Environment;
    Driver drv;
    Transaction tr;
    // Transactor transactor;
    // mailboxes

    function new();
        drv = new();
        tr = new();
    endfunction //new()

    function void gen_cfg();
        `SV_RAND_CHECK(tr.randomize());
        // other things
    endfunction

    function void build();
        // connecting components
    endfunction

    function void run();
        // start driving, recording the results
        // inject dropping in pre_tx() and add coverage check in post_tx()
        // transactor.run();
        drv.run();
    endfunction

    function void wrap_up();
        // do nothing here
    endfunction
endclass //Environment

// the main 
program automatic test;
    Environment env;
    Driver_cbs_drop dcd;
    Driver_cbs_coverage dcc;

    initial begin
        env = new();
        env.gen_cfg();
        env.build();

        dcd = new();                    // Create error injection callback
        dcc = new();                    // Create coverage function callback
        env.drv.cbs.push_back(dcd);     // Put into driver's Q
        env.drv.cbs.push_back(dcc);     // Put into driver's Q

        env.run();
        env.wrap_up();
    end
endprogram

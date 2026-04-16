`ifndef CALLBACK_TEST_SV
`define CALLBACK_TEST_SV

`include "callback.sv"

// Partial exmaple
class Driver;
    Driver_cbs cbs[$];                                              // Queue of callback objects (use virtual classes as handles)
    mailbox agt2drv;

    task run();
        bit drop;
        Transaction tr;                                             // here cannot be BaseTr, as tr will be instansiated (virtual class BaseTr cannot be instansiated)

        forever begin
            drop = 0;
            agt2drv.get(tr);                                        // Agent to driver mailbox
            foreach(cbs[i])
                cbs[i].pre_tx(tr, drop);
            if (drop)
                continue;
            $display("transmit(tr)");                               // Actual work
            foreach(cbs[i])
                cbs[i].post_tx(tr);
        end
    endtask //automatic
endclass //Driver



program automatic test;
    Envirnoment env;

    initial begin
        env = new();
        env.gen_cfg();
        env.build();

        begin
            // Driver_cbs_drop dcd = new();                            // Create error injection callback
            // env.drv.cbs.push_back(dcd);                             // Put the callback handle into driver's queue
            Driver_cbs_scoreboard dcs = new(env.scb);               // Create scoreboard callback
            env.drv.cbs.push_back(dcs);                             // Put into driver's queue
        end

        env.run();
        env.wrap_up();
    end

endprogram

`endif
// Layered testbench with environment
//   Scenario           Generator                                   Environment
//                          |
//   Functional         Agent       ->      Scoreboard      ->      Checker
//                          |                                           ^
//   Command            Driver              Assertions              Monitor
//                          |               ^   ^   ^
//   Signal                         ->      DUT             ->          ^
//

// import SV_RAND_CHECK macro
`include "include.svh"

// Agent Class
// The agent class that sits between the Generator and the Driver
class Agent;
    mailbox #(Transaction) gen2agt, agt2drv;
    Transaction tr;

    function new(input mailbox #(Transaction) gen2agt, agt2drv);
        this.gen2agt = gen2agt;
        this.agt2drv = agt2drv;
    endfunction

    task run();
        // forever shouldn't be used in the simulation
        forever begin
            // Get transaction from upstream block (Generator)
            gen2agt.get(tr);
            // do some processing
            $display("@%0t: Get transaction from Generator", $time);
            #($urandom_range(5));
            // Send it to downstream block (Driver)
            agt2drv.put(tr);
        end
    endtask

    task wrap_up();
        // Empty for now
    endtask
endclass //Agent

// Configuration Class
// allows you to randomize the configuration of your system for every simulation
class Config;
    rand bit [31:0] run_for_n_trans;
    constraint reasonable {
        run_for_n_trans inside {[1:1000]};
    }
endclass //Config

// Monitor Class
class Monitor;
    // DUT and Monitor are connected with an interface called my_bus with signal out1 and out2
    // use virtual handle to access signals and clocking block
    virtual my_bus          bus_if;
    mailbox #(OutputTrans)  mbx;

    function new(virtual my_bus bus_if, mailbox #(OutputTrans) mbx);
        this.bus_if = bus_if;
        this.mbx = mbx;
    endfunction

    task run();
        // OutputTrans handle
        OutputTrans trans;
        forever begin
            // The interface my_bus has a clocking block cb, on every active edge
            @(bus_if.cb) begin
                // create a new object
                trans = new();
                // assign them to an object of type OutputTrans
                trans.out1 = bus_if.out1;
                trans.out2 = bus_if.out2;
                // place the object in a mailbox
                mbx.put(trans);
            end
        end
    endtask
endclass //Monitor

// Environment Class
// holds the Generator, Agent, Driver, Monitor, Checker, Scoreboard, and Config objects
// and the mailboxes between them.
class Environment;
    Generator   gen;
    Agent       agt;
    Driver      drv;
    Monitor     mon;
    Checker     chk;
    Scoreboard  scb;
    Config      cfg;
    mailbox #(Transaction) gen2agtm, agt2drv, mon2chk;

    function new();
        cfg = new();
    endfunction

    function void gen_cfg();
        `SV_RAND_CHECK(cfg.randomize());
    endfunction

    function void build();
        // Initialize mailboxes
        gen2agt = new();
        agt2drv = new();
        mon2chk = new();

        // Initialize transactors
        // Generator -> Agent -> Driver
        gen = new(gen2agt);
        agt = new(gen2agt, agt2drv);
        drv = new(agt2drv);
        // Monitor -> Checker
        mon = new(mon2chk);
        chk = new(mon2chk);
        // scoreboard configurate
        scb = new(cfg);
    endfunction

    task run();
        fork
            gen.run(cfg.run_for_n_trans);
            agt.run();
            drv.run();
            mon.run();
            chk.run();
            scb.run(cfg.run_for_n_trans);
        join
    endtask

    task wrap_up();
        fork
            gen.wrap_up();
            agt.wrap_up();
            drv.wrap_up();
            mon.wrap_up();
            chk.wrap_up();
            scb.wrap_up();
        join
    endtask
endclass //Environment

// Test Program
program automatic test;
    Environment env;

    initial begin
        env = new();
        env.gen_cfg();
        env.build();
        env.run();
        env.wrap_up();
    end
endprogram


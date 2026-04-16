// See more details in testbench_with_threads_IPC.sv within folder threads_interprocess
class Environment;
endclass //Environment

virtual class TestBase;
    Environment env;
    pure virtual task run_test();
    function new();
        env = new();
    endfunction
endclass


class TestRegistry;
    static TestBase registry[string];

    static function void register(string name, TestBase t);
        registry[name] = t;
    endfunction // register

    static function TestBase get_test();
        string name;
        if (!$value$plusargs("TESTNAME=%s", name))
            $display("ERROR: No + TESTNAME switch found");
        return registry[name];
    endfunction
endclass


class TestSimple extends TestBase;
    // never use virtual for constructor, as it's not an override
    function new();
        super.new();
        TestRegistry::register("TestSimple", this);         // this object handle is passed
    endfunction //new()

    // Override
    virtual task run_test();
        $display("%m");
        env.gen_config();
        env.build();
        env.run();
        env.warp_up();
    endtask

endclass //TestSimple


// you can create a test class that injects new behavior by 
// changing the generator’s blueprint to create bad transactions
class TestBad extends TestBase;
    function new();
        super.new();
        TestRegistry::register("TestBad", this);
    endfunction

    virtual task run_test();
        $display("%m");
        env.gen_config();
        env.build();
        begin
            BadTr bad = new();
            env.gen.blueprint = bad;
        end
        env.run();
        env.warp_up();
    endtask
endclass


program automatic test;
    TestBase tb;
    TestBad  TestBad_handle;

    initial begin
        tb = TestRegistry::get_test();
        tb.run_test();
        // TestBad_handle = new();                      // don't do like this
        // TestBad_handle = TestRegistry::get_test();   // get static handle 
    end

endprogram
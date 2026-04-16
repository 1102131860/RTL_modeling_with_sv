`ifndef PARAMETERIZED_CLASS_SV
`define PARAMETERIZED_CLASS_SV

`include "inheritance.sv"

parameter int SIZE = 100;

class Stack #(type T=int);
    local T stack[SIZE];                                            // Holds data values
    local int top;                                                  // initialized with 0 (without calling new())

    function void push(input T i);                                  // Push value on top
        stack[top++] = i;
    endfunction

    function T pop();                                               // remove value from top
        return stack[--top];
    endfunction

endclass //IntStack

// Sharing Parameterized Classes
class GenBase;
endclass //GenBase

class Generator #(type T=BaseTr) extends GenBase;
    mailbox #(Transaction) gen2drv;                                 // the object in mailbox can only be acutual class object instead of virtual class
    T blueprint;                                                    // Blueprint object

    function new(input mailbox #(Transaction) gen2drv);
        this.gen2drv = gen2drv;
        blueprint = new();                                          // create default
    endfunction

    task run(input int num_tr = 10);
        T tr;
        repeat (num_tr) begin
            `SV_RAND_CHECK(blueprint.randomize());                  // randomize
            `SV_CAST_CHECK($cast(tr, blueprint.copy()));            // Make a copy
            gen2drv.put(tr);                                        // send to driver
        end
    endtask

endclass //Generator

`endif

program automatic test;
    // initial begin
    //     Stack #(real) rStack;                                       // Specialize the stack class

    //     rStack = new();                                             // Construct a stack of reals
    //     for (int i = 0; i < SIZE; i++)
    //         rStack.push(i*2.5);                                     // Push values onto stack

    //     for (int i = 0; i < SIZE; i++)
    //         $display("%.2f", rStack.pop());                         // Pop values off stack
    // end

    initial begin
        Generator #(Transaction) gen;
        mailbox #(Transaction) gen2drv;
        gen2drv = new(1);                                               // bounded mailbox with size = 1
        gen = new(gen2drv);

        $display("$typename() of gen is %s", $typename(gen));           // returns the name of the parameter type or class name for a handle
        $display("$bits() of gen is %s", $bits(gen));                   // return the width of the parameter or the number of bits required to hold an expression as a bit stream 
        // here $bits(gen) returns a @ because it's a refence without certain size

        fork
            gen.run(10);

            repeat(10) begin
                Transaction tr;
                gen2drv.peek(tr);                                       // Get next transaction
                tr.display();
                gen2drv.get(tr);                                        // Remove transaction
            end
        join_any
    end

    // GenBase gen_queue[$];
    // Generator #(Transaction) gen_good;
    // Generator #(BadTr) gen_bad;
    // mailbox #(Transaction) gen2drv;

    // initial begin
    //     gen2drv = new(1);
    //     gen_good = new(gen2drv);
    //     gen_queue.push_back(gen_good);
    //     gen_bad = new(gen2drv);                                         // This is bad generator, as you initialized the generator for BaseTr which actually cannot be instantiated
    //     gen_queue.push_back(gen_bad);                                   // Save it in the same queue
    // end

endprogram


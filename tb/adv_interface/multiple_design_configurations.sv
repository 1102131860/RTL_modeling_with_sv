// Interface for 8-bit counter
interface X_if #(BIT_WIDTH = 8) (input logic clk);
    logic [BIT_WIDTH-1:0] din, dout;
    logic reset_l, load;

    clocking cb @(posedge clk);
        output din, load;
        input  dout;
    endclocking

    // the always block waits until the clocking block changes, then 
    // prints the values of the signals at the end of the time slot with $strobe
    // always @(posedge clk) may lead the race with DUT
    always @cb
        $strobe("@%0t: %m: out=%d, in=%d, ld=%0d, r=%0d", $time, dout, din, load, reset_l);

    modport DUT (
        input  clk, din, reset_l, load,
        output dout
    );

    modport TB (
        clocking cb,
        output reset_l
    );
endinterface //X_if

// Using Typedefs with Virtual Interfaces
typedef virtual X_if.TB vx_if;

// Simple 8-bit counter with load and active-low reset
module counter (X_if.DUT xi);
    logic [$bits(xi.din)-1:0] count;
    assign xi.dout = count;

    always @(posedge xi.clk or negedge xi.reset_l) begin
        if (!xi.reset_l)
            count <= '0;
        else if (xi.load)
            count <= xi.din;
        else
            count <= count + 1'b1;
    end
endmodule

class Driver;
    vx_if vxi;
    int id;

    function new(input vx_if vxi, input int id);
        this.vxi = vxi;
        this.id = id;
    endfunction //new()

    task reset();
        $display("@%0t: Diver [%0d]: Start reset", $time, id);
        // Reset the device
        vxi.reset_l <= '1;                              // the negedge of reset_l will drive counter to asynchronously reset
        vxi.cb.load <= '0;                              // to deliminate the glitch, give DUT a expected state
        vxi.cb.din  <= '0;                              // other two inputs of cb should also be stable
        @(vxi.cb) vxi.reset_l <= '0;                    // wait for one cycle and de-assert reset_l (asynchronous signal) to start reset
        @(vxi.cb) vxi.reset_l <= '1;                    // after clear for one cycle, assert reset_l to stop reset
        $display("@%0t: Driver[%0d]: End reset", $time, id);
    endtask

    task load_op();
        $display("@%0t: Diver[%0d]: Start load", $time, id);
        vxi.cb.load <= '1;                              // assert load
        vxi.cb.din <= $bits(vxi.cb.dout)'($urandom());  // apply stimulus immediately
        ##1 vxi.cb.load <= '0;                          // wait for one cycle, deassert load
        $display("@%0t Driver[%0d]: End load", $time, id);

        $display("@%0t Driver[%0d]: Start count 5 times", $time, id);
        repeat (5) @(vxi.cb);                           // counter starts to count 5 times
        $display("@%0t Driver[%0d]: End count 5 times", $time, id);
    endtask
endclass //Driver

program automatic test #(parameter NUM_XI = 2);
    vx_if vxi[];                                        // virtual interface array
    Driver driver[];

    initial begin : tb_init                             // give a name to block
        a1: assert (NUM_XI > 0)
        else $error("%m NUM_XI is not a postive number");

        //These two lines just allow visibility of signals in the simulation
        $vcdpluson; //Starts recording, in the VPD file, the transition times and values for the nets and registers
        $vcdplusmemon;   //Records value changes and times for memories and multidimensional arrays

        vxi = new[NUM_XI];
        driver = new[NUM_XI];

        // Connect local virtual interface to top
        vxi = $root.top.xi;                             // xi are actual interfaces, and instantiate at the top
        // Create N drivers
        foreach (driver[i])
            driver[i] = new(vxi[i], i);                 // need to instantiate each diver here
        
        foreach (driver[i]) begin                       // after instantiation
           automatic int j = i;                         // pass automatic j instead of static i (all the threads use the same i)
           fork begin
               driver[j].reset();                       // firstly reset
               driver[j].load_op();                     // then load
           end join_none 
        end

        wait fork;                                      // wait all threads finish
    end
endprogram

module top;
    parameter NUM_XI = 2;                               // number of design instance
    parameter BIT_WIDTH = 8;

    // Clock generator
    bit clk = '0;
    always #20 clk = ~clk;

    // Instaniate NUM_XI intefaces
    X_if #(.BIT_WIDTH(BIT_WIDTH)) xi[NUM_XI] (clk);

    // Instantiate the testbench, passing the number of interfaces
    test #(.NUM_XI(NUM_XI)) tb();

    // Generate NUM_XI counter instances
    generate
        for (genvar i = 0; i < NUM_XI; i++) begin : count_blk // don't forget to give generate a name
            counter c(xi[i]);
        end
    endgenerate
endmodule

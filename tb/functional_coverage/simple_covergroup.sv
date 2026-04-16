`include "include.svh"

interface busifc(input bit clk);
    bit [31:0] data;
    bit [ 2:0] dst;

    clocking cb @(posedge clk);
        output data, dst;
    endclocking

    modport TB (
        input clk,
      	output data, dst,
        clocking cb
    );

endinterface //busifc

// busifc: bus interface; TB is the modport
program automatic test(busifc.TB ifc);
    class Transaction;
        rand bit [31:0] data;
        rand bit [ 2:0] dst;                                    // Eight dst port numbers
    endclass //Transaction

    Transaction tr;                                             // Transaction to be sampled

    covergroup CovDst2;
        coverpoint tr.dst;                                      // Measure coverage
    endgroup

    CovDst2 ck;                                                 // handle of coverage group

    initial begin
        tr = new();                                             // Instantiate transaction
        ck = new();                                             // Instantiate group
        repeat (32) begin                                       // Run a few cycles, you can increase this, and at some point, the dst will be all coverred
            @ifc.cb begin                                       // Wait a cycle
                `SV_RAND_CHECK(tr.randomize());                 // Create a transaction
                ifc.cb.dst  <= tr.dst;                          // and transmit
                ifc.cb.data <= tr.data;                         // onto interface
                
                // Gather coverage
                ck.sample();
            end
        end
    end
endprogram

module top;
    // clk generate
    bit clk = '0;
    always #5 clk = ~clk;

    // interface instantiate
    busifc ifc(.clk(clk));

    // test instantiate
  test t0(.ifc(ifc));
    
endmodule

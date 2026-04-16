interface simple_bus(input bit clk);
    bit   write_ena;
    event write_event;                          // put the event into the interface as well
endinterface

module mem (simple_bus sb);
    bit [7:0] data, addr;
    int unsigned tmp1, tmp2;

    // At every posedge edge, change the values
    always_ff @(posedge sb.clk) begin
        tmp1 = $urandom_range(0, 255);
        tmp2 = $urandom_range(0, 255);
        data <= tmp1[7:0];
        addr <= tmp2[7:0];
    end

    // trigger event
    always @(posedge sb.clk)
        if (sb.write_ena) -> sb.write_event;

    // property
    property write_p;
        @(posedge sb.clk) sb.write_ena;
    endproperty

    // assertion
    write_ena_assert: assert property (write_p)
        else $display("@%0t: write ena fails", $time);

    // SVA (system verilog asssertion) coverage
    write_ena_cover: cover property (write_p) begin
    end // Nothing to do here, avoid NULL Lint warning 
endmodule

program automatic test (simple_bus sb);
    // cover group and sample with event
    // similarly to 'covergroup <COVERGROUP_NAME> with function sample (arguments)'
    covergroup Write_cg @(sb.write_event);
        coverpoint $root.top.m1.data;
        coverpoint $root.top.m1.addr;
    endgroup

    Write_cg wcg;

    initial begin
        //These two lines just allow visibility of signals in the simulation
        $vcdpluson; //Starts recording, in the VPD file, the transition times and values for the nets and registers
        $vcdplusmemon;   //Records value changes and times for memories and multidimensional arrays
      
        wcg = new();
        sb.write_ena = '1;                       // Apply stimulus here, without clokcing block, use blocking assignment
        #1000 sb.write_ena = '0;
        #10 sb.write_ena = '1;
        #1000 $display("@%0t ======Finish Simulation======", $time);
    end
endprogram

module top;
    bit clk = '0;
    always #5 clk = ~clk;

    simple_bus sb(.clk(clk));

    mem  m1(.sb(sb));
    test t1(.sb(sb));
endmodule

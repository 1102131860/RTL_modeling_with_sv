// Interface with Parallel Protocol
// send a transaction between two blocks using the interface signals
// send the address and data in parallel across two 8-bit buses
// initiator => target
interface simple_if(input logic clk);
    logic [7:0] addr, data;
    bus_cmd_e cmd;

    modport TARGET (
        input  addr, data, cmd,
        import task targetRev(output bus_cmd_e c, logic [7:0] a, d)     // don't forget to use import
    );

    modport INITIATOR (
        output addr, cmd, data,
        import task initiatorSend(input bus_cmd_e c, logic[7:0] a, d)   // don't forget to use import
    );

    // Parallel send
    task initiatorSend(input bus_cmd_e c, logic [7:0] a, d);
        @(posedge clk);
        cmd <= c;
        addr <= a;
        data <= d;
    endtask

    // Parallel receive
    task targetRev(output bus_cmd_e c, logic [7:0] a, d);
        @(posedge clk);
        a = addr;                                                       // use non-blocking assignments to 
        d = data;                                                       // immediately sample the bus values
        c = cmd;                                                        // and void race conditions
    endtask
endinterface //simple_if

// Interface with Serial Protocol
// It has the same interface and routine names as Parallel Protocol
// so you can swap between the two without having to change any design or testbench code
// initiator -> target
interface simple_if(input logic clk);
    logic addr, data;
    logic start = 0;
    bus_cmd_e cmd;

    modport TARGET (
        input  addr, data, cmd,
        import task targetRev(output bus_cmd_e c, logic [7:0] a, d)
    );

    modport INITIATOR (
        output addr, cmd, data,
        import task initiatorSend(input bus_cmd_e c, logic [7:0] a, d)
    );

    // Serial send
    task initiatorSend(input bus_cmd_e c, logic [7:0] a, d);
        @(posedge clk);
        start <= 1;
        cmd   <= c;
        addr  <= a[0];
        data  <= d[0];

        for (int i = 0; i < $size(a); i++) begin
            addr <= a[i]; 
            data <= d[i];
            @(posedge clk);                                         // wait 1 cycle to send following a[i] and d[i]
            start <= 0;                                             // start only sets up for 1 cycle
        end
        cmd <= IDLE;                                                // back to IDLE state
    endtask

    // Serial receive
    task targetRev (output bus_cmd_e c, logic [7:0] a, d);
        @(posedge start);
        c = cmd;                                                    // non-blocking assignments
        foreach (a[i]) begin          
            a[i] = addr;                                            // use non-blocking assignments to mmediately
            d[i] = data;                                            // sample the bus values and void race conditions
            @(posedge clk);                                         // wait another cycle to receive following addr and data
        end
    endtask
endinterface //simple_if

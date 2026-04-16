module ref;
    // global variables
    logic [31:0] addr, data;
    
    task automatic bus_read(input logic [31:0] addr,
                            ref   logic [31:0] data);   // the data argument is passed with its reference, and as a result, 
                                                        // @data statement triggers as soon as data changes in the task
                                                        // If you had declared data as output, the @data statement would not
                                                        // trigger until the end of bus transaction (it will have a
                                                        // @negedge bus_grant delay)
        // Request bus and drive address
        bus_request <= 1'b1;
        @(posedge bus_grant) bus_addr <= addr;

        // Wait for data from memory
        @(posedge bus_enable) data <= bus_data;

        // Release bus and wait for grant
        bus_request <= 1'b0;
        @(negedge bus_grant);        
    endtask //automatic

    initial begin
        fork
            bus_read(addr, data);
            begin
               @data;                                   // Trigger on data change
               $display("Read %h from bus", data);
            end
        join
    end

endmodule
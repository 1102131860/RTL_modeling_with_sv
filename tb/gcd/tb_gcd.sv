module tb_gcd;

    parameter WIDTH = 8;
    //=============== Generate the clock =================
    localparam CLK_PERIOD = 40; //Set clock period: 40 ns
    //localparam OFFSET = 0.125 * CLK_PERIOD; //not needed for pre-synthesis simulation
    localparam DUTY_CYCLE = 0.5;

    //define clock
    logic clk_i;
    
    initial begin
	    forever begin   //run the clock forever	
            #(CLK_PERIOD*DUTY_CYCLE) clk_i = 1'b1; //wait 10 ns then set clock high
            #(CLK_PERIOD*DUTY_CYCLE) clk_i = 1'b0; //wait 10 ns then set clock low
	    end
	end

    //======== Define wires going into GCD module ========
    logic             reset_i;          // global
    logic             valid_o;          // valid
    logic [WIDTH-1:0] a_i, b_i;         // operands
    logic [WIDTH-1:0] gcd_o;            // gcd output
    logic             valid_i;          // start

    // Signals to monitor internal `a` and `b`
    logic [WIDTH-1:0] a_o, b_o;

    //========= Instantiate a gcd module ==============
    gcd #(WIDTH) gcd0 (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .valid_i(valid_i),
        .a_i(a_i),
        .b_i(b_i),
        .gcd_o(gcd_o),
        .valid_o(valid_o),
        .a_o(a_o),                  // Connect to internal signal 'a'
        .b_o(b_o)                   // Connect to internal signal 'b'
    );

    initial begin
        //These two lines just allow visibility of signals in the simulation
        $vcdpluson; //Starts recording, in the VPD file, the transition times and values for the nets and registers
        $vcdplusmemon;   //Records value changes and times for memories and multidimensional arrays

        $display("\n--------------Beginning Simulation!--------------\n");
        @(posedge clk_i);

        initialize_signals();
        @(posedge clk_i);

        // Call the new test cases
        gcd_test_case(60, 84);      //this is where you're calling the test task written below
        wait_clock_cycles(10) ;      //a delay statement of 5 cycles

        gcd_test_case(84, 60);
        wait_clock_cycles(10);       //a delay statement of 5 cycles

        gcd_test_case(0, 10);
        wait_clock_cycles(5);       //a delay statement of 5 cycles

        gcd_test_case(0, 0);
        wait_clock_cycles(5);       //a delay statement of 5 cycles

        gcd_test_case(9, 9);
        #1000                       //a delay statement of 1000ns

        $display("\n-------------Finished Simulation!----------------\n");
        $finish;
    end

    //========= Record Outputs ===========
    initial begin
        forever begin //run this block forever, starting at the beginning of the simulation
            @(posedge clk_i) begin
                if (valid_o == 1'b1) begin  //if valid_o is high, record the value of the GCD.
                    $display("Result:\t%d", gcd_o);                 // Display ends with a "\n"
                    // $display("Internal a: %d, b: %d", a_o, b_o);    // Display internal values
                    @(negedge valid_o);     //wait till it goes low to keep looking for new results
                end
            end
        end
    end

    //Task to set the initial state of the signals. Task is called up above
    task initialize_signals();
    begin
        $display("--------------Initializing Signals---------------\n");
        reset_i = 1'b1;
        valid_i = 1'b0;
        a_i = '0;
        b_i = '0;
    end
    endtask

    // New generic task for testing any pair of inputs
    task gcd_test_case(input logic [WIDTH-1:0] a_value, input logic [WIDTH-1:0] b_value);
    begin
        $display("Testing GCD of %d and %d", a_value, b_value);
        reset_i <= 1'b0;    // Enable the GCD module
        @(posedge clk_i);   // Wait for one clock cycle to ensure reset is processed

        a_i <= a_value;     // Apply input values
        b_i <= b_value;
        valid_i <= 1'b1;
        @(posedge clk_i);

        valid_i <= 1'b0; 
        a_i <= 0;
        b_i <= 0;
        @(posedge clk_i);   // This task ends as soon as the inputs have been pulsed. Doesn't wait for results.
    end
    endtask

    // Task to wait for a specified number of clock cycles
    task wait_clock_cycles(input int num_cycles);
        for (int i = 0; i < num_cycles; i++) begin
            @(posedge clk_i);
        end
    endtask

endmodule 

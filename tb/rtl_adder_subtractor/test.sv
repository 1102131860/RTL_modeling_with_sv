module test (
    input logic[31:0]       sum,
    input logic             clk,
    output logic[31:0]      a, b,
    output logic            mode
);

    timeunit 1ns;
    timeprecision 1ns;

    // generate stimulus
    initial begin
        // These two lines just allow visibility of signals in the simulation
        $vcdpluson;         //Starts recording, in the VPD file, the transition times and values for the nets and registers
        $vcdplusmemon;      //Records value changes and times for memories and multidimensional arrays

        repeat (10) begin
            @(negedge clk);
            void'(std::randomize(a) with {a >= 10; a <= 20;});
            void'(std::randomize(b) with {b <= 10;});
            void'(std::randomize(mode));
            // Here you must wait until next falling edge, because the rtl_adder_subtractor works at rising edge (wait for at least half a cycle)
            @(negedge clk) check_results;
        end
        @(negedge clk) $finish;
    end

    // verify results
    task check_results;
        $display("At %0d: \t a=%0d b=%0d mode=%b sum=%0d", $time, a, b, mode, sum);
        case (mode)
            1'b0:
                if (sum !== a + b)
                    $error("expected sum = %0d", a + b);
                else 
                    $display("Sum Result Correct!!!");
            1'b1:
                if (sum !== a - b)
                    $error("expected sum = %0d", a - b);
                else
                    $display("Subtract Result Correct!!!");
        endcase
    endtask
    
endmodule
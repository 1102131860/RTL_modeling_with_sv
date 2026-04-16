// Pseduorandom Number Generators

program automatic PRNG;
    bit [31:0] state = 32'h12345678;
    
    function bit [31:0] my_random();
        bit [63:0] s64;
        // square the state to produce a 64-bit value
        s64 = state * state;
        // take the middle 32 bits, then add the original value
        state = (s64 >> 16) + state;
        return state;
    endfunction //my_random

    task automatic display();
        for (int i = 0; i < 10; i++) begin
            state = my_random();
            $display("Iteration %0d: %0d", i, state);
        end
    endtask //display

    initial begin
        display();

        state = 32'hFEDCBA98;
        display();

        state = 32'h12345678;
        display();
    end

endprogram // PRNG

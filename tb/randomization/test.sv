`include "include.svh"

program automatic test;

    // initial begin
        // Packet p;
        // for (int i = 0; i < 5; i++) begin
        //     $display("=======================Randomization %0d=============================", i);
        //     p = new();
        //     // don't randomize before changing constraints
        //     // forbid the default constraints for src and set the new constraints
        //     p.c.constraint_mode(0);
        //     // after set the constraint then start randomize
        //     `SV_RAND_CHECK(p.randomize() with {src > 255; src < 1024;});
        //     $display("p.src = %x, p.dst = %x", p.src, p.dst);
        //     $write("p.data: ");
        //     foreach(p.data[i])
        //         $write("%x ", p.data[i]);
        //     $display("\np.kind = %x", p.kind);
        //     $display("");
        // end
    // end

    // initial begin
    //     Fib fib;
    //     int count[int], maxx[$];                        // associative array and queue

    //     fib = new();                                    // don't need to create an array of handles
    //     repeat (20_000) begin
    //         `SV_RAND_CHECK(fib.randomize());            // Count the number of hits
    //         count[fib.f]++;
    //     end
    //     maxx = count.max();                             // Get largest value in count

    //     // Print histgram of count
    //     foreach(count[i]) begin
    //         $write("count[%3d]=%5d ", i, count[i]);
    //         repeat (count[i]*40/maxx[0]) $write("=");
    //         $display("");
    //     end 
    // end

    // initial begin
    //     Days days;
    //     days = new();

    //     days.choices = {Days::SUN, Days::SAT};
    //     `SV_RAND_CHECK(days.randomize());
    //     $display("Random weekend day %s", days.choice.name());

    //     days.choices = {Days::MON, Days::TUE, Days::WED, Days::THU, Days::FRI};
    //     `SV_RAND_CHECK(days.randomize());
    //     $display("Random week day %s", days.choice.name());
    // end

    initial begin
        UniqueArray ua;
        ua = new(.max_array_size(50));
        repeat (10) begin
            `SV_RAND_CHECK(ua.randomize());
            ua.display();
        end
    end

    // initial begin
    //     RandArray ra;
    //     repeat (3) begin
    //         ra = new();
    //         `SV_RAND_CHECK(ra.randomize());
    //         foreach(ra.array[i])
    //             $write("%4d ", ra.array[i].value);
    //         $display(""); 
    //     end
    // end

endprogram

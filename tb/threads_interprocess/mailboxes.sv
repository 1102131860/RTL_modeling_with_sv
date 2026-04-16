`include "include.svh"

// Auctually it's an unsynchronous interprocess communications
// at first time, since the mailbox is unbounded, and generator put all the transactions into mailboxes
// at second time, the dirver get all the transactions
// program automatic mailbox_test;
//     class Transaction;
//         rand bit [7:0] src, dst;
//         constraint c_dist {
//             src dist {
//                 0:= 2, 
//                 [1:127]:=5, 
//                 [128:255]:=3
//             };
//             dst dist {
//                 0:/0, 
//                 [1:127]:/1,
//                 [128:255]:/2
//             };
//         }

//         function void display();
//             $display("src: %x, dst: %x", src, dst);
//         endfunction

//     endclass //Transaction

//     class Generator;
//         Transaction tr;
//         mailbox #(Transaction) mbx;                                                     // mailbox works like a handle

//         function new(input mailbox #(Transaction) mbx);
//             this.mbx = mbx;
//         endfunction //new()

//         task run(input int count);
//             repeat (count) begin
//                 tr = new();
//                 `SV_RAND_CHECK(tr.randomize());
//                 mbx.put(tr);                                                            // send out transaction
//                 $write("Send transaction: ");
//                 tr.display();
//             end
//         endtask
//     endclass //Generator

//     class Driver;
//         Transaction tr;
//         mailbox #(Transaction) mbx;

//         function new(input mailbox #(Transaction) mbx);
//             this.mbx = mbx;
//         endfunction //new()

//         task run(input int count);
//             repeat (count) begin
//                 mbx.peek(tr);                                                       // Fetch the transcation
//                 $write("Drive transaction: ");
//                 tr.display();
//                 mbx.get(tr);                                                        // Remove the fetched transcation from mailbox
//             end
//         endtask
//     endclass //Driver

//     mailbox #(Transaction) mbx;
//     Generator gen;
//     Driver drv;
//     int count;

//     initial begin
//         mbx = new();                                                               // Mailbox size = 0 (unbondded), compare with any positive numbers (e.g., 2)
//         gen = new(mbx);
//         drv = new(mbx);
//         count = 10;

//         fork
//             gen.run(count);
//             drv.run(count);
//         join
//     end

// endprogram


// This is bounded mailbox which can synchronoize inter-threads
// It will block Producer when the mailbox is full, and block Consumer when mailbox is empty
// However, the element that leads to the full mailbox can still be inserted into mailbox
// program automatic bounded;
//     mailbox #(int) mbx;

//     initial begin
//         mbx = new(1);                                                               // Mailbox size = 1

//         fork
//             // Producer thread
//             for (int i = 1; i < 4; i++) begin
//                 $display("Producer: before put (%0d)", i);
//                 mbx.put(i);
//                 $display("Producer: after  put (%0d)", i);
//             end
//             // Consumer thread
//             repeat(3) begin
//                 int j;
//                 #1 mbx.get(j);
//                 $display("Consumer: after  get (%0d)", j);
//             end
//         join
//     end

// endprogram

// Producer: before put (1)
// Producer: after  put (1)
// Producer: before put (2) <- Actually, put(2) has put 2 into mailbox, "after put(2)" is blocked
// Consumer: after  get (1) <- Once consumer gets (1) from mailbox, prodcuer is also free-locked; a data race between producer puts (3) and consumer gets (2) 
// Producer: after  put (2) <- "after put (2)" now can execute
// Producer: before put (3) <- producer puts (3) overtakes consumer gets (2)
// Consumer: after  get (2)
// Producer: after  put (3)
// Consumer: after  get (3)



// If the consumer loop started with a get() instead of the peek()
// the transaction would be immediately removed from the mailbox,
// so the Producer could wake up before the consumer finished with with transaction
// This is actually the Data Race's side effects
// program automatic synchronized_threads_using_bounded_mailbox_and_peak;
//     mailbox #(int) mbx;

//     class Producer;
//         task run();
//             for (int i = 1; i < 4; i++) begin
//                 $display("Producer: before put (%0d)", i);
//                 mbx.put(i);
//             end
//         endtask
//     endclass //Producer

//     class Consumer;
//         task run();
//             int i;
//             repeat (3) begin
//                 mbx.peek(i);                                                            // Peek integer from mbx
//                 $display("Consumer: after  peek (%0d)", i);
//                 mbx.get(i);                                                             // remove integer from mbx (you have get i via peek)
//             end
//         endtask
//     endclass //Consumer

//     Producer p;
//     Consumer c;

//     initial begin
//         // Construct mailbox, producer, consumer
//         mbx = new(1);                                                                   // bounded mailbox with size = 1
//         p = new();
//         c = new();

//         // Run the prodcuer and consumer in parallel without synchronziations
//         fork
//             p.run();
//             c.run();
//         join
//     end
    
// endprogram

// You can see that the Producer and Consumer are in lockstep,
// but the Producer is still one transaction ahead of the Consumer
// This is because a bounded mailbox with size=1 only blocks when
// you try to do a put of the second transaction.
// Producer: before put (1)
// Producer: before put (2)  <- 2 has been put into mailbox when calling put(), after calling put(), then prodcuer blocks
// Consumer: after  peek (1) <- after producer blocks, consumer starts to peek
// Consumer: after  peek (2) <- consumer will peek 2 successfully as 2 does in mailbox, after calling get(), then consumer blocks
// Producer: before put (3)
// Consumer: after  peek (3)
// Producer puts 2 before blocking is called 'Producer gets ahead of Consumer'



// Synchronized Threads Using a Mailbox and Event
// program automatic mbx_evt;
//     mailbox #(int) mbx;
//     event handshake;

//     class Producer;
//         task run();
//             for (int i = 1; i < 4; i++) begin
//                 $display("Producer: before put (%0d)", i);
//                 mbx.put(i);
//                 // waiting for handshake edge change, then continue loop (not only the display)
//                 @handshake $display("Producer: after  put (%0d)", i);
//             end
//         endtask
//     endclass //Producer

//     class Consumer;
//         task run();
//             int i;
//             repeat (3) begin
//                 // Read and remove integer from mbx
//                 mbx.get(i);
//                 $display("Consumer: after  get (%0d)", i);
//                 // trigger handshake
//                 ->handshake;
//             end
//         endtask
//     endclass //Consumer

//     Producer p;
//     Consumer c;

//     initial begin
//         p = new();
//         c = new();
//         mbx = new();

//         // Run the producer and consumer in parallel
//         fork
//             p.run();
//             c.run();
//         join
//     end

// endprogram



// Synchronized Threads Using Two Mailboxes
// or 1 mailbox 1 semaphore (initial no key)
program automatic mbx_mbx2;
    mailbox #(int) mbx, rtn;
    semaphore sem;

    class Producer;
        task run();
            int k;
            for (int i = 1; i < 4; i++) begin
                $display("Producer: before put (%0d)", i);
                mbx.put(i);
                // try to get ACK from consumer
                rtn.get(k);
                // sem.get(1);
                $display("Producer: after  get (%0d)", k);
            end
        endtask
    endclass //Producer
    
    class Consumer;
        task run();
            int i;
            repeat (3) begin
                // Read and remove integer from mbx
                $display("Consumer: before get");
                mbx.get(i);
                $display("Consumer: after  get (%0d)", i);
                // send ACK to producer, -i just indicates it's a ACK and good for debug
                rtn.put(-i);
                // sem.put(1);
            end
        endtask
    endclass //Consumer
    
    Producer p;
    Consumer c;

    initial begin
        p = new();
        c = new();
        mbx = new();
        rtn = new();
        sem = new(0);   // no key

        // Run the producer and consumer in parallel
        fork
            p.run();
            c.run();
        join
    end


endprogram
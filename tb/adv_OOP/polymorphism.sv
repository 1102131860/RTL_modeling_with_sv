`ifndef POLYMORPHISM_SV
`define POLYMORPHISM_SV

// `include "include.svh"
`include "inheritance.sv"

program automatic polymorphism;
    Transaction tr;
    BadTr bad1, bad2, bad3;

    initial begin
        bad1 = new();
        tr = bad1;                                              // base handle points to the derived object

        `SV_RAND_CHECK(tr.randomize());                         // randomize the BadTr object
        tr.display();                                           // use BadTr.display to show the results

        // Here you get can directly fetch src but not bad_csm
        $display("src: %h", tr.src);
        // $display("bad_csm: %h", tr.bad_csm);                 // compiler will say tr doesn't have attributes bad_csm

        // Check the object type & copy. Simulation error if dismatch
        // If suceesful, bad2 points to the object referenced by tr
        `SV_CAST_CHECK($cast(bad2, tr));                        // this is a shallow copy, as it casts without copy()
        $display("bad_csm: %h", bad2.bad_csm);

        // Deep Copy
        // bad2.copy() return a Transaction to the hanlde bad3 when bad3 is null or copy value from bad2 to bad3 when bad3 is not nul
        // bad3 = bad2.copy();                                  // not allow derived handle directly points to a base object
        bad3 = new();                                           // make sure bad3 is instanized before calling bad2.copy(bad3)
        bad2.copy(bad3);                                        // bad2 is deeply copied into bad3; pay attention to the order
        // `SV_CAST_CHECK($cast(bad3, bad2.copy()));            // without bad3 instanized firstly

        // Compare
        $write("Before changing bad2.src: ");
        $display("bad2 %s bad3", (bad2.compare(bad3) ? "==" : "!="));
        bad2.src = 32'h12345678;
        $write("After changing bad2.src: ");
        $display("bad2 %s bad3", (bad2.compare(bad3) ? "==" : "!="));

        // Let's check how many objects are created and which handles point to them
        $display("There are %0d BaseTr objects are created", BaseTr::count);
        $display("The id of Transaction Tr: %0d", tr.id);
        $display("The id of BadTr bad1: %0d", bad1.id);
        $display("The id of BadTr bad2: %0d", bad2.id);
        $display("The id of BadTr bad3: %0d", bad3.id);
    end
    
endprogram

`endif
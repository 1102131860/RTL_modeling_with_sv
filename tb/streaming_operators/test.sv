// Avoid undefined macro Transaction
typedef class Transaction;

program automatic test;
    Transaction tr, tr2;
    byte b[$];

    initial begin
        tr = new();
        tr.addr = 32'ha0a0a0a0;
        tr.csm = '1;
        foreach(tr.data[i])
            tr.data[i] = i;

        tr.pack(b);
        $write("Pack results: ");
        foreach(b[i])
            $write("%h ", b[i]);
        $display("");

        tr2 = new();
        tr2.unpack(b);
        tr2.display();

        $display("There are %0d transactions", Transaction::count);
    end

endprogram

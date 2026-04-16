// Avoid macro undefined in compilation
typedef class MemTrans;

program automatic test;
    MemTrans mt1, mt2;

    initial begin
        mt1 = new(.in_address(4'd2));
        // $display("last_address: %4b", MemTrans::last_address);
        MemTrans::print_last_address();
        mt2 = new(.in_data_in(8'd3), .in_address(4'd4));
        // $display("last_address: %4b", MemTrans::last_address);
        MemTrans::print_last_address();

        mt1.address = 4'hF;
        $display("mt1:");
        // mt1.print();
        mt1.print_all();
        $display("mt2:");
        // mt2.print();
        mt2.print_all();

        // explicitly deallocate
        mt2 = null;
    end

endprogram

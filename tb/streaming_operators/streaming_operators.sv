// module basic_streaming_operator;

//     initial begin
//         int h;
//         bit [7:0] b, g[4], j[4] = '{8'ha, 8'hb, 8'hc, 8'hd};    // only array b is packed
//                                                                 // only unpacked array j has been initialized
//                                                                 // 1010(a), 1011(b), 1100(c), 1101(d) 
//                                                                 // reverse bit-by-bit: 0101(5), 1101(d), 0011(3), 1011(b)
//         bit [7:0] q, r, s, t;

//         h = {>>{j}};                                            // 32'h0a0b0c0d pack array into int; same with >>byte{j}
//         h = {<<{j}};                                            // 32'hb030d050 reverse bits
//         h = {<<byte{j}};                                        // resever byte-by-byte: 32'h0d0c0b0a
        
//         {>>{g}} = {<<byte{j}};                                  // d, c, b, a unpacked into unpacked array
//                                                                 // same with {<<{g}} = {>>byte{j}}
       
//         b = {<<{8'b0011_0101}};                                 // b = '{1010_1100}, reverse bits
//         b = {<<4{8'b0011_0101}};                                // b = '{0101_0011}, reverse hexidecimal

//         {>>{q, r, s, t}} = j;                                   // scatter j into multiple bytes
//         h = {<<byte{q, r, s, t}};                               // rerverse bytes into h; same with {>>{t, s, r, q}}
//     end
    
// endmodule

// module converting_between_queues_with_streaming_operator;
    
//     initial begin
//         bit [15:0] wq[$] = {16'h1234, 16'h5678};
//         bit [7:0]  bq[$];

//         // Convert word array to bytes
//         bq = {>>{wq}};                                          // 12, 34, 56, 78; same with {>>byte{wq}} or better {>>8{wq}}

//         // Convert byte array to words
//         bq = {8'h98, 8'h76, 8'h54, 8'h32};
//         wq = {>>{bq}};                                          // 9876, 5432; same with {>>16{bq}}
//     end

// endmodule

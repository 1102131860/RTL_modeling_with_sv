//
// Rotate an input vector left the number of times specified
// by a rotation factor input.
//

module rotate_left_rfactor_times
# (parameters N = 8)
(
    input  logic[N-1:0]         data_in,            // N-bit input
    input  logic[$clog2(N)-1:0] rfactor,            // ceiling log2 of N
    output logic[N-1:0]         data_out            // N-bit output
);

    logic[N*2-1:0] temp;

    assign temp = {data_in, data_in} << rfactor;    // rotate left
    // assign temp = {data_in, data_in} >> rfactor; // rotate right
    assign data_out = temp[N*2-1:N];                // select left half of temp
    // assign data_out = temp[N-1:0];               // select right half of temp

    // assign data_out = N'({data_in, data_in} >> rfactor);  // equal to, temp = {data_in, data_in} >> rfactor; data_out = temp[N-1:0]; cast result to 8 bits
    // assign data_out = $bits(out)'({data_in, data_in} >> rfactor); // $bits() system function can also used for the size of a size cast

endmodule

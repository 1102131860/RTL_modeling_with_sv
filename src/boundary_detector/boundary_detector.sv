//
// Decoder that sets a flag whenever address is on a quadrant boundary of the address range

module boundary_detector 
# (parameter N = 16)
(
    input  logic[N-1:0]      address,                   // address bus
    output logic             boundary_flag              // set when address is at q quadrant boundary
);
    
    always_comb begin
        boundary_flag = (address inside {(0),           // quad 1
                                        (((2**N)/4)*1), // quad 2
                                        (((2**N)/4)*2), // quad 3
                                        (((2**N)/4)*3)  // quad 4
                                        });
    end

endmodule

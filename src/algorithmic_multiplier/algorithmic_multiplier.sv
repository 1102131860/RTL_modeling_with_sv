module algorithmic_multiplier
import definitions_pkg::*;
(
    input  logic[3:0]   a, b,
    output logic[7:0]   result
);
    
    assign result = multiply_f(a, b);

endmodule

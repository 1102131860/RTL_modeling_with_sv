//
// 8-bit status register that stores multiple input values
//
// ----------------------------------------------------------
// | int_en | unused | unused | zero | carry | neg | parity |
// ----------------------------------------------------------
// NOTE: not-used bits are set to a constant 1

module status_reg 
(
    input  logic         clk,        // register clock
    input  logic         rstN,       // active-low reset
    input  logic         int_en,     // 1-bit interrupt enable
    input  logic         zero,       // 1-bit result = 0 flag
    input  logic         carry,      // 1-bit result overflow flag
    input  logic         neg,        // 1-bit negative result flag
    input  logic[1:0]    parity,     // 2-bit parity bits
    output logic[7:0]    status      // 8-bit status register output
);

    always_ff @(posedge clock or negedge rstN)
        if (!rstN)
            status <= {1'b0, 2'b11, 5'b0};
        else
            status <= {int_en, 2'b11, zero, carry, neg, parity};
    
endmodule

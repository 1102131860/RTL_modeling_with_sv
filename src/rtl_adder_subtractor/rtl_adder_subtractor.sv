module rtl_adder_subtractor (
    input logic         clk,
    input logic         mode,
    input logic[31:0]   a, b,
    output logic[31:0]  sum  
);

    always_ff @(posedge clk) begin
        if (mode == 0)
            sum <= a + b;
        else
            sum <= a - b;        
    end
    
endmodule

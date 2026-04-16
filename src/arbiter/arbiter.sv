interface arbiter #(
    parameter N = 4
)(
    input logic clk
);
    logic           rstN;
    logic[0:N-1]    requests, grants;

    // Clocking Domain Encapulation
    // use negedge of clk when testing
    clocking cb @(negedge clk);
        // default input #1 output #2;
        // inputs are sampled 2 timeunits after the posedge of clk, input #2
        // outputs are driven 1 timeunits after the posedge of clk, output #1
        input  #2 grants;
        output #1 rstN, requests;
    endclocking

    modport DUT_ports (
        input  clk, rstN, requests,
        output grants
    );

    // rstN can be blocking assigned without constraint of cb 
    modport TEST_ports (
        input  clk, grants,
        output rstN, requests,
        import cb
    );

endinterface

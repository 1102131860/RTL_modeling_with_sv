///////////////////////////////////////////////////////////
// Simple AMBA AHB Interface -- SystemVerilog-2012 style
///////////////////////////////////////////////////////////

interface simple_ahb
# (parameter DWIDTH = 32)
(
    input logic hclk,           // bus transfer clk
    input logic hresetN         // bus reset, active low
    // input logic chip_clk,    // external clock from the chip
    // input logic chip_rstN,   // bus resetm active low
);

    logic[31:0] haddr;          // transfer start address
    logic[DWIDTH-1:0] hwdata;   // data sent to slave
    logic[DWIDTH-1:0] hrdata;   // return data from slave
    logic[2:0]  hsize;          // transfer size
    logic       hwrite;         // 1 for write, 0 for read
    logic       hready;         // 1 for transfer finished
    // additional AHB signals only used by bus master
    logic[3:0]  hport;          // transfer protection mode
    logic[2:0]  hburst;         // transfer burst mocde
    logic[1:0]  htrans;         // transfer type

    // generate AHB clock (divide-by-two of chip_clk)
    // always_ff @(posedge chip_clk or negedge chip_rstN)
    //     if (!chip_rstN)
    //         hclk <= '0;
    //     else
    //         hclk <= ~hclk;      // divide by 2, half-clock

    // // synchronize traiiling edge of hresetN to hclk
    // logic restN_tmp;            // temp varibale used inside the interface
    // always_ff @(posedge hclk or negedge chip_rstN)
    //     if (!chip_rstN) begin   // asynchronous active-low reset
    //         restN_tmp <= '0;
    //         hresetN   <= '0;
    //     end
    //     else begin
    //         restN_tmp <= '1;    // begin end of reset
    //         hresetN   <= restN_tmp; // stabilize reset
    //     end

    // calculate parity of data (odd parity)
    function automatic logic parity_gen(logic[31:0] data);
        return (^data);        // reduced to 1-bit
    endfunction

    // check data matches the calculated parity
    function automatic logic parity_chk(logic[31:0] data, logic parity);
        return (parity === ^data);  // 1 = OK; 0 = parity error
    endfunction

    // master module port directions
    modport master_ports
    (
        input  hclk, hresetN,                   // from chip level
        input  hrdata, hready,                  // from AHB slave
        output haddr, hwdata, hsize, hwrite,    // to AHB slave
        // additional AHB signals only used by bus master
        output hport, hburst, htrans
        // function import
        import parity_gen, parity_chk
    );

    // slave module port directions
    modport slave_prots
    (
        input  hclk, hresetN,                   // from chip level
        input  haddr, hwdata, hsize, hwrite,    // from AHB master
        output hrdata, hready                   // to AHB master
        import parity_chk                       // function import
    );
    
endinterface

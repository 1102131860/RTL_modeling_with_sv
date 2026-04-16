`ifndef _ASYNC_FIFO_PKG_SV
`define _ASYNC_FIFO_PKG_SV

// Package for asynchronous FIFO parameters and types
package async_fifo_pkg;
    `ifdef SIM
        localparam int DATA_WIDTH    = `DATA_WIDTH;
        localparam int FIFO_DEPTH    = `FIFO_DEPTH;
    `else
        localparam int DATA_WIDTH    = 8;
        localparam int FIFO_DEPTH    = 16;
    `endif
    localparam int PTR_WIDTH     = $clog2(FIFO_DEPTH) + 1;

    // Binary -> Gray conversion
    function automatic [PTR_WIDTH-1:0] bin2gray([PTR_WIDTH-1:0] b);
        return b ^ (b >> 1);
    endfunction

    // Gray -> Binary conversion (not used)
    function automatic [PTR_WIDTH-1:0] gray2bin([PTR_WIDTH-1:0] g); 
        gray2bin[PTR_WIDTH-1] = g[PTR_WIDTH-1];
        for (int i = PTR_WIDTH-2; i >= 0; i--)
            gray2bin[i] = gray2bin[i+1] ^ g[i];
    endfunction
endpackage

`endif

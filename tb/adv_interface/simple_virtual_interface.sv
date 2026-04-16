// Physical Interfaces
// Rx interface with modports and clocking block
interface Rx_if (input logic clk);
    logic [7:0] data;
    logic soc, en, clav, rclk;

    clocking cb @(posedge clk);
        output data, soc, clav;         // Directions are relative
        input  en;                      // to the testbench
    endclocking

    modport TB (
        clocking cb                     // directly assign with clocking block
    );

    modport DUT (
        output en, rclk,
        input  data, soc, clav
    );
endinterface //Rx_if

interface Tx_if(input logic clk);
    logic [7:0] data;
    logic soc, en, clav, tclk;

    clocking cb @(posedge clk);
        input  data, soc, en;
        output clav;
    endclocking

    modport TB (
        clocking cb
    );

    modport DUT (
        output data, soc, en, tclk
        input  clav
    );
endinterface //Tx_if

typedef virtual Rx_if.TB vRx_t;             // band to modport (TB) or Rx_if
typedef virtual Tx_if.TB vTx_t;             // or you can use parameteric class #(type VIF = virtual Tx_if.TB)
`define ATM_CELL_SIZE 4

class Mointor;
    int     stream_id;
    mailbox rcv_mbx;
    vTx_t   Tx;                             // hold (virtual) interface handle to refer the actual interface  

    function new(input mailbox rcv_mbx, input int stream_id, input vTx_t Tx);
        this.stream_id = stream_id;
        this.rcv_mbx   = rcv_mbx;
        this.Tx        = Tx;
    endfunction //new()

    task run();
        ATM_Cell ac;

        fork begin
            // Initialize output signals
            Tx.cb.clav <= 0;                // Not ready to receive
            @Tx.cb begin
                $display("@%0d: Monitor::run[%0d] starting", $time, stream_id);
                forever
                    receive_cell(ac);
            end
        end join_none
    endtask

    task receive_cell(inout ATM_Cell ac);   // ref is Okay as well
        bit [7:0] bytes[];

        bytes = new[ATM_CELL_SIZE];
        ac = new();                         // Initialize the cell

        ##1 Tx.cb.clav <= '1;               // Wait for 1 clocking block to assert ready to receive
        while (Tx.cb.soc !== 1'b1)          // '!==' to compare logic types
            @Tx.cb;                         // keep wait (after 1 clock check Tx.cb.soc again)
        
        foreach (bytes[i]) begin
            while (Tx.cb.en != 0)           // '!=' to compare enable
                @Tx.cb;                     // keep wait

            bytes[i] = Tx.cb.data;          // record data
            ##1 Tx.cb.clav <= '0;           // Deassert flow control (so that Tx continues sending)
        end

        ac.byte_unpack(bytes);
        $display("@%0d: Monitor::run(%0d) received cell vci=%h", $time, stream_id, ac.vci);

        rcv_mbx.put(ac);                    // send cell to scoreboard
    endtask
endclass //Mointor

// Skip the virtual interface array variables, and make an array in the port list
program automatic test(Rx_if.TB Rx[4], Tx_if.TB Tx[4], output logic rst);
    Driver drv[4];
    Mointor mon[4];
    Scoreboard scb[4];

    initial begin
        foreach (scb[i]) begin
            scb[i] = new(i);
            drv[i] = new(scb[i].exp_mbx, i, Rx[i]);
            mon[i] = new(scb[i].rcv_mbx, i, Tx[i]);
        end

        // Other actions
    end
endprogram

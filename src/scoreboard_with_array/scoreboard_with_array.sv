class scoreboard_with_array;

    // user-defined type
    typedef struct packed {
        bit [7:0]   addr;
        bit [7:0]   pr;
        bit [15:0]  data;
    } packet_t;

    // queue
    packet_t scb[$];

    function automatic void check_addr (input bit [7:0] addr);
        // intq = {}; not `{};
        // the initial size of intq is 0, $size(intq) = 0;
        int intq[$];

        // if finds a valid index, $size(intq) will be 1, and intq[0] will be the index of addr
        intq = scb.find_index() with (item.addr == addr);
        case (intq.size)
            0: $display("Addr %h not found in scoreboard", addr);
            1: begin
                $display("Hit Addr %h at index %0d of scoreboard", addr, intq[0]);
                scb.delete(intq[0]);
                $display("Delete addr %h in scoreboard", addr);
            end
            default: $display("ERROR: Multiple hits for addr %h", addr);
        endcase
    endfunction

endclass

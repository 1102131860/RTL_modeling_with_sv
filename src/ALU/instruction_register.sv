// This is actually a RAM
module instruction_register
    import definitions_pkg::*;                               // wildcard import the packag
(
    input logic             clk, rstN, load_en;
    input data_t            op_a, op_b,
    input operand_type_t    op_type,
    input op_t              opcode,
    input logic[4:0]        write_pointer, read_pointer,
    output instr_t          iw
);

    instr_t iw_reg[0:31];                                   // array of structure, it's a unpacked array of 32 instructions

    // write to the register array
    always_ff @(posedge clk or negedge rstN)                // async reset
        if (!rstN) begin                                    // active-low reset
            foreach (iw_reg[i])                             // for (int i = 0; i < 32; i++)
                iw_reg[i] <= '{opcode:ADD, default:0};      // reset values, or don't forget ' (assign bit size)
        end
        else if (load_en) begin 
            case (op_type)
                SIGNED  : iw_reg[write_pointer] <= '{opcode, op_type, op_a.s_data, op_b.s_data}; 
                UNSIGNED: iw_reg[write_pointer] <= '{opcode, op_type, op_a.u_data, op_b.u_data};
            endcase
        end

    // read from the register array
    assign iw = iw_reg[read_pointer];

endmodule

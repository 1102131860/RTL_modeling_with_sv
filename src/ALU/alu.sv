module alu
    import definitions_pkg::*;                  // wildcard import the package
(
    input logic     clk, rstN,
    input instr_t   iw,                         // input is a structure
    output data_t   alu_out                     // output is a union
);

    always_ff @(posedge clk or negedge rstN)    // async reset 
        if (!IrstN)                             // active-low
            alu_out <= '0; 
        else begin
            if (iw.op_type == SIGNED) begin     // signed_ops
                case (iw.opcode)
                    ADD : alu_out.s_data <= iw.op_a.s_data + iw.op_b.s_data;
                    SUB : alu_out.s_data <= iw.op_a.s_data - iw.op_b.s_data;
                    MULT: alu_out.s_data <= iw.op_a.s_data * iw.op_b.s_data;
                    DIV : alu_out.s_data <= iw.op_a.s_data / iw.op_b.s_data;
                endcase
            end
            else begin
                case (iw.opcode)                // unsigned_ops
                    ADD : alu_out.u_data <= iw.op_a.u_data + iw.op_b.u_data;
                    SUB : alu_out.u_data <= iw.op_a.u_data - iw.op_b.u_data;
                    MULT: alu_out.u_data <= iw.op_a.u_data * iw.op_b.u_data;
                    DIV : alu_out.u_data <= iw.op_a.u_data / iw.op_b.u_data;
                endcase
            end
        end

endmodule
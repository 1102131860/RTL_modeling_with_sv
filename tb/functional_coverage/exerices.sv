program automatic exercise;
    typedef enum bit [2:0] {ADD, SUB, MULT, DIV} opcode_e;

    class Transaction;
        rand opcode_e opcode;
        rand byte operand1;
        rand byte operand2;
    endclass

    Transaction tr;

    covergroup Covcode @(posedge clk);                  // assume the opcodes are valid on the positive edge of signal clk
        option.per_instance = 1;                        // don't forget this

        opcode_cp: coverpoint tr.opcode {
            bins add_or_sub     = {ADD, SUB};           // shall take on the values ADD or SUB
            bins sub_after_add  = (ADD => SUB);         // shall take on the values ADD followed by SUB
            illegal_bins il     = {DIV};                // must not equal DIV
            ignore_bins others  = default;              // avoid other bins
        }

        operand1_cp: coverpoint tr.operand1 {
            bins max_neg    = {-128};                   // shall take on the values maximum negative (-128)
            bins zero       = {0};                      // 0
            bins max_pos    = {127};                    // 127
            bins misc       = default;                  // a default bin
        }
        
        opcode_operand1: cross opcode_cp, operand1_cp {
            bins exercise_5 = binsof(opcode_cp.add_or_sub) && (
                              binsof(operand1_cp.max_neg) || 
                              binsof(operand1_cp.max_pos)
            );
            ignore_bins rest = default;
            option.weight = 5;
        }
    endgroup

    Covcode ck;

    initial begin
        ck = new();
        ck.sample();
        $display("%.2f", ck.get_inst_coverage());       // instance level, or ck.operand1_cp.get_coverage() to see operand1_cp
        $display("%.2f", Covcode::get_coverage());      // group level, or Covcode::opcode_cp.get_coverage() to see opcode_cp
    end

endprogram
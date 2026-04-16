// Bus operation, byte, word, or longword
class Busop;
	// Operand length
	typedef enum bit [1:0] {BYTE, WORD, LWRD} length_e;
	rand length_e len;
	rand bit [31:0] addr;
	rand bit io_space_mode;
	
	// Weights for dist constraint
	bit [31:0] w_byte = 1, w_word = 3, w_lwrd = 5;
	
	constraint c_len {
		len dist {
			BYTE := w_byte,
			WORD := w_word,
			LWRD := w_lwrd
		};
		// Implication operation ->
		// A -> B  is idential to !A || B
		// if io_space_mode == 1'b1, addr[31] must be 1'b1
		// if io_space_mode != 1'b1, addr[31] could be 1'b1 or not
		io_space_mode -> addr[31] == 1'b1;
		// or you can write as 
		// if (io_space_mode)
		//     addr[31] == 1'b1;

		// Bidirection operation <->
		// A <-> B is idential to A XNOR B
		// i.e. if A is true, B must be true as well
		// if A is false, B must be false either
	}

endclass

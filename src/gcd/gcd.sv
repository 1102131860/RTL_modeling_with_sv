/******************************************************************************
 Module Name : gcd
 Description :
	 Greatest Common Divisor
	 ! gcd( 6, 2) = 2
	 ! gcd( 9,12) = 3
	 ! gcd(18,12) = 6
*******************************************************************************/

typedef enum logic[1:0] {
	IDLE,  // Waiting for input 
    CALC,  // Performing the GCD calculation
    DONE   // Calculation finished, output is valid
} state_t;

module gcd 
    #(
        parameter WIDTH = 8
    )
    (
	    input  logic            clk_i, reset_i,   // global
	    input  logic            valid_i,        // valid in
	    input  logic [WIDTH-1:0]a_i, b_i,       // operands
	    output logic [WIDTH-1:0]gcd_o,          // gcd output
	    output logic            valid_o,         // valid out
        output logic [WIDTH-1:0]a_o,b_o         // Outputs to monitor internal `a` and `b`
    );

	// Internal signals
    state_t state, next_state;   // State and next state
    logic [WIDTH-1:0] a, b;      // Registers to hold the inputs a_i and b_i
    logic [WIDTH-1:0] gcd_reg;   // Register to store the GCD result

	// Assign outputs
    assign gcd_o = gcd_reg;
    assign valid_o = (state == DONE);  // Valid output only in the DONE state
    assign a_o = a;
    assign b_o = b;

	// Next state logic and GCD calculation
	always_comb begin
        next_state = state;                         // equals below, IDIE: if (valid_i) else next_state = state
                                                    // CALC: if (a == 0 || b == 0) else next_state = state
                                                    // DONE: if (!valid_i) else next_state = state
		case(state)
			IDLE: begin 
				if (valid_i) begin
					next_state = CALC;
				end
			end
		
			CALC: begin
				if (a == 0 || b == 0) begin
                    next_state = DONE;
				end 
			end

			DONE: begin
                if (!valid_i) begin
                    next_state = IDLE;
                end
            end

			default: begin 
				// Default next state
                next_state = state;
			end
		endcase
	end

	// GCD logic
    always_ff @(posedge clk_i or posedge reset_i) begin
        if (reset_i) begin
            a <= 0;
            b <= 0;
            gcd_reg <= 0;
			state <= IDLE;
        end else begin
			state <= next_state;		                // assign next state to state

            case (state)
                IDLE: begin
                    if (valid_i) begin
                        a <= a_i;
                        b <= b_i;
                    end
                end

                CALC: begin
                    if (a > b) begin
                        a <= a - b;  // Subtract b from a
                    end else begin   // a <= b
                        b <= b - a;  // Subtract a from b
                    end

					if (a == 0 || b == 0) begin 
						gcd_reg <= (a == 0) ? b : a;	// Assign the GCD value
					end
                end

                DONE: begin
                    // Stay in done state until valid_i is low
                end
            endcase
        end
    end
    
endmodule
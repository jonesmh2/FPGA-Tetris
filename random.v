// Note: This module was generated with the assistance of Google Gemini
module random (
    input clk,
    input rst,
	 input wire en,
    output wire [2:0] random_out
);

    reg [2:0] lfsr;
    wire feedback;

    // Standard 3-bit LFSR polynomial: x^3 + x^2 + 1
    // The feedback taps are bits 2 and 1.
    assign feedback = lfsr[2] ^ lfsr[1];
	
	initial begin
		lfsr = 3'b001;
	end
	
    always @(posedge clk or negedge rst) begin
        if (rst == 1'b0) begin
            // Seed the LFSR. This CANNOT be 3'b000.
            //lfsr <= 3'b001; 
        end else begin
            // Shift left and insert the new calculated bit at position 0
				if (en == 1'b1)
					lfsr <= {lfsr[1:0], feedback}; 
        end
    end

    // Map the native 1 to 7 range down to 0 to 6 (000 to 110)
    assign random_out = lfsr - 3'd1;

endmodule

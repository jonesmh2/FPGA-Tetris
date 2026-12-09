module seven_segment (input [3:0]i, output reg [6:0]o);

	always @(*)
		begin
			case (i)
				4'd0: o = 7'b0111111;
				4'd1: o = 7'b0000110;
				4'd2: o = 7'b1011011;
				4'd3: o = 7'b1001111;
				4'd4: o = 7'b1100110;
				4'd5: o = 7'b1101101;
				4'd6: o = 7'b1111101;
				4'd7: o = 7'b0000111;
				4'd8: o = 7'b1111111;
				4'd9: o = 7'b1101111;
				4'd10: o = 7'b1000000;
				default: o = 7'b0111111;

			endcase
			o = ~o;
		end

endmodule
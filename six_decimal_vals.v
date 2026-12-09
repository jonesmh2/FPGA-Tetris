module six_decimal_vals (
input [14:0]score,
input [7:0]level,
input game_over,
output [6:0]seg7_dig5,
output [6:0]seg7_dig4,
output [6:0]seg7_dig3,
output [6:0]seg7_dig2,
output [6:0]seg7_dig1,
output [6:0]seg7_dig0
);

reg [3:0] level_1_digit;
reg [3:0] level_0_digit;
reg [3:0] score_3_digit;
reg [3:0] score_2_digit;
reg [3:0] score_1_digit;
reg [3:0] score_0_digit;

always @(*)
	begin
		if (game_over == 1'b1) begin
			level_1_digit = 4'd10;
			level_0_digit = 4'd10;
		end else begin
			level_1_digit = level / 10;
			level_0_digit = level % 10;
		end
		score_3_digit = score / 1000;
		score_2_digit = score / 100 % 10;
		score_1_digit = score % 100 / 10;
		score_0_digit = score % 10;
	end

/* instantiate the modules for each of the seven seg decoders */
seven_segment dig5(level_1_digit, seg7_dig5);
seven_segment dig4(level_0_digit, seg7_dig4);
seven_segment dig3(score_3_digit, seg7_dig3);
seven_segment dig2(score_2_digit, seg7_dig2);
seven_segment dig1(score_1_digit, seg7_dig1);
seven_segment dig0(score_0_digit, seg7_dig0);

endmodule
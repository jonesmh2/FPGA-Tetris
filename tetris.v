module tetris (
   input CLOCK_50,
   input [3:0] KEY,
	input [9:0] SW,
	output [6:0] HEX0,
	output [6:0] HEX1,
	output [6:0] HEX2,
	output [6:0] HEX3,
	output [6:0] HEX4,
	output [6:0] HEX5,
	output		          		VGA_BLANK_N,
	output reg	     [7:0]		VGA_B,
	output		          		VGA_CLK,
	output reg	     [7:0]		VGA_G,
	output		          		VGA_HS,
	output reg	     [7:0]		VGA_R,
	output		          		VGA_SYNC_N,
	output		          		VGA_VS
);

	wire clk;
	assign clk = CLOCK_50;
	wire rst;
	assign rst = KEY[3];
	 
	wire [6:0]seg7_dig0;
	wire [6:0]seg7_dig1;
	wire [6:0]seg7_dig2;
	wire [6:0]seg7_dig3;
	wire [6:0]seg7_dig4;
	wire [6:0]seg7_dig5;

	assign HEX0 = seg7_dig0;
	assign HEX1 = seg7_dig1;
	assign HEX2 = seg7_dig2;
	assign HEX3 = seg7_dig3;
	assign HEX4 = seg7_dig4;
	assign HEX5 = seg7_dig5;
	
	six_decimal_vals hex_display(.score(score), .level(level), .game_over(game_over), .seg7_dig5(seg7_dig5), .seg7_dig4(seg7_dig4), .seg7_dig3(seg7_dig3), .seg7_dig2(seg7_dig2), .seg7_dig1(seg7_dig1), .seg7_dig0(seg7_dig0));
	
	reg [14:0] score;
	reg [7:0] level;
	reg [3:0] rows_cleared;
	reg [27:0] speed;
	reg [27:0] output_speed;
	 
   wire w_active;
   wire [9:0] w_x, w_y;
	 
	wire block_landed;
	 
	wire game_over;
    
   // Wires for button pulses and grid coordinates
   wire move_left, move_right, rotate;
   wire [3:0] current_grid_x;
   wire [4:0] current_grid_y;
	 
	reg do_drop_block;
	 
	reg [3:0] x0;
	reg [3:0] x1;
	reg [3:0] x2;
	reg [3:0] x3;
	reg [4:0] y0;
	reg [4:0] y1;
	reg [4:0] y2;
	reg [4:0] y3;
	 
	reg [4:0] shift_y;
	reg [3:0] shift_x1;
	reg [3:0] shift_x2;
	reg [3:0] shift_x3;
	reg [3:0] shift_count1;
	reg [3:0] shift_count2;
	reg [4:0] shift;
	
	
	reg [199:0] board;

   // Instantiate Edge Detectors for KEY[3:0]
   edge_detector btn0 (.clk(clk), .btn_n(KEY[0]), .pulse(move_right));
   edge_detector btn1 (.clk(clk), .btn_n(KEY[1]), .pulse(move_left));
	edge_detector btn2 (.clk(clk), .btn_n(KEY[2]), .pulse(rotate));

   // Instantiate Game Controller
   game_controller logic_ctrl (
		.clk(clk),
		.rst(rst),
      .btn_left(move_left),
      .btn_right(move_right),
		.fast_SW(SW[0]),
		.do_drop_block(do_drop_block),
		.level(level),
		.speed(speed),
		.x0(x0), .x1(x1), .x2(x2), .x3(x3), .y0(y0), .y1(y1), .y2(y2), .y3(y3),
		.board(board),
      .grid_x(current_grid_x),
      .grid_y(current_grid_y),
		.block_landed(block_landed),
		.game_over(game_over)
	);

	vga_controller the_vga(
		.clk(clk),
		.rst(rst),

		.vga_clk(VGA_CLK),

		.hsync(VGA_HS),
		.vsync(VGA_VS),

		.active_pixels(w_active),

		.xPixel(w_x),
		.yPixel(w_y),

		.VGA_BLANK_N(VGA_BLANK_N),
		.VGA_SYNC_N(VGA_SYNC_N)
	);
	
	//  Pass grid coordinates to Pattern Generator
	pattern_generator pattern_gen (
		.clk(clk), .rst(rst), .x(w_x), .y(w_y), .active(w_active),
		.grid_x(current_grid_x), .grid_y(current_grid_y), .board(board), .rotate(rotate), .block_landed(block_landed), .game_over(game_over),
      .r(VGA_R), .g(VGA_G), .b(VGA_B),
		.x0(x0), .x1(x1), .x2(x2), .x3(x3), .y0(y0), .y1(y1), .y2(y2), .y3(y3)
    );
	 
	reg [5:0] S;	 
	reg [5:0] NS;

	parameter START = 6'd0,
				DROP_BLOCK = 6'd1,
				BEGIN_SHIFT = 6'd2,
				Q_Y = 6'd3,
				Q_X1 = 6'd4,
				I_B1 = 6'd5,
				INC_C1 = 6'd6,
				INC_X1 = 6'd7,
				I_C1 = 6'd8,
				SET_SHIFT = 6'd9,
				Q_SHIFT = 6'd10,
				Q_X2 = 6'd11,
				SHIFT_ABOVE = 6'd12,
				INC_X2 = 6'd13,
				INC_SHIFT = 6'd14,
				SET_TOP = 6'd15,
				Q_X3 = 6'd16,
				I_B2 = 6'd17,
				INC_C2 = 6'd18,
				INC_X3 = 6'd19,
				I_C2 = 6'd20,
				INC_Y = 6'd21,
				RST_VALS = 6'd22,
				INC_SCORE = 6'd23,
				INC_LEVEL = 6'd24,
				IS_GAME_OVER = 6'd25,
				DONE = 6'd26,
				ERROR = 6'd27;
				
	always @ (posedge clk or negedge rst)
	begin
		if (rst == 1'b0)
			S <= START;
		else
			S <= NS;
	end

	always @ (*)
	begin
		case (S)
			START:
			begin
				NS = DROP_BLOCK;
			end
			DROP_BLOCK:
			begin
				if (do_drop_block == 1'b0) begin
					NS = BEGIN_SHIFT;
				end else
					NS = DROP_BLOCK;
			end
			
			
			BEGIN_SHIFT:
			begin
				NS = Q_Y;
			end
			
			Q_Y:
			begin
				if (shift_y > 5'd0)
					NS = Q_X1;
				else
					NS = INC_SCORE;
			end
			
			Q_X1:
			begin
				if (shift_x1 < 4'd10)
					NS = I_B1;
				else
					NS = I_C1;
			end
			
			I_B1:
			begin
				if (board[(shift_y * 10) + shift_x1] == 1'b1)
					NS = INC_C1;
				else
					NS = INC_X1;
			end
			
			INC_C1:
			begin
				NS = INC_X1;
			end
			
			INC_X1:
			begin
				NS = Q_X1;
			end
			
			I_C1:
			begin
				if (shift_count1 == 4'd10)
					NS = SET_SHIFT;
				else
					NS = INC_Y;
			end
			
			SET_SHIFT:
			begin
				NS = Q_SHIFT;
			end
			
			Q_SHIFT:
			begin
				if (shift > 5'd0)
					NS = Q_X2;
				else
					NS = SET_TOP;
			end
			
			Q_X2:
			begin
				if (shift_x2 < 4'd10)
					NS = SHIFT_ABOVE;
				else
					NS = INC_SHIFT;
			end
			
			SHIFT_ABOVE:
			begin
				NS = INC_X2;
			end
			
			INC_X2:
			begin
				NS = Q_X2;
			end
			
			INC_SHIFT:
			begin
				NS = Q_SHIFT;
			end
			
			SET_TOP:
			begin
				NS = Q_X3;
			end
			
			Q_X3:
			begin
				if (shift_x3 < 4'd10)
					NS = I_B2;
				else
					NS = I_C2;
			end
			
			I_B2:
			begin
				if (board[(shift_y * 10) + shift_x3] == 1'b1)
					NS = INC_C2;
				else
					NS = INC_X3;
			end
			
			INC_C2:
			begin
				NS =	INC_X3;
			end	
			
			INC_X3:
			begin
				NS =	Q_X3;
			end	
			
			I_C2:
			begin
				if (shift_count2 != 4'd10)
					NS = INC_Y;
				else
					NS = RST_VALS;
			end
			
			INC_Y:
			begin
				NS = RST_VALS;
			end
			
			RST_VALS:
			begin
				NS = Q_Y;
			end
			
			INC_SCORE:
			begin
				NS = INC_LEVEL;
			end
			
			INC_LEVEL:
			begin
				NS = IS_GAME_OVER;
			end
			
			IS_GAME_OVER:
			begin
				if (game_over == 1'b1)
					NS = DONE;
				else
					NS = DROP_BLOCK;
			end
			DONE:
			begin
				NS = DONE;
			end
			default NS = ERROR;
		endcase
	end

	always @ (posedge clk or negedge rst)
	begin
		if (rst == 1'b0) begin
			board <= 200'd0;
			do_drop_block <= 1'b1;
			
			shift_y <= 5'd19;
			shift_x1 <= 4'd0;
			shift_x2 <= 4'd0;
			shift_x3 <= 4'd0;
			shift_count1 <= 4'd0;
			shift_count2 <= 4'd0;
			shift <= 5'd19;
			
			score <= 15'd0;
			level <= 8'd1;
			rows_cleared <= 3'd0;
			
			speed <= 28'd30000000;
			
		end else begin
			case(S)
				DROP_BLOCK:
				begin
					if (block_landed == 1'b1) begin
						// save block to board
						board[y0*10 + x0] <= 1'b1;
						board[y1*10 + x1] <= 1'b1;
						board[y2*10 + x2] <= 1'b1;
						board[y3*10 + x3] <= 1'b1;
						do_drop_block <= 1'b0;
					end
				end
				
				BEGIN_SHIFT:
				begin
					shift_y <= 5'd19;
					shift_x1 <= 4'd0;
					shift_x2 <= 4'd0;
					shift_x3 <= 4'd0;
					shift_count1 <= 4'd0;
					shift_count2 <= 4'd0;
					shift <= 5'd19;
					rows_cleared <= 3'd0;
				end
				
				INC_C1:
				begin
					shift_count1 <= shift_count1 + 1'b1;
				end
				
				INC_X1:
				begin
					shift_x1 <= shift_x1 + 1'b1;
				end
				
				SET_SHIFT:
				begin
					shift <= shift_y;
					rows_cleared <= rows_cleared + 1'b1;
				end
				
				SHIFT_ABOVE:
				begin
					board[shift*10 + shift_x2] <= board[(shift - 1'b1)*10 + shift_x2];
				end
				
				INC_X2:
				begin
					shift_x2 <= shift_x2 + 1'b1;
				end
				
				INC_SHIFT:
				begin
					shift <= shift - 1'b1;
					shift_x2 <= 4'd0;
				end
				
				SET_TOP:
				begin
					board[9] = 1'b0;
					board[8] = 1'b0;
					board[7] = 1'b0;
					board[6] = 1'b0;
					board[5] = 1'b0;
					board[4] = 1'b0;
					board[3] = 1'b0;
					board[2] = 1'b0;
					board[1] = 1'b0;
					board[0] = 1'b0;
				end
				
				INC_C2:
				begin
					shift_count2 <= shift_count2 + 1'b1;
				end
				
				INC_X3:
				begin
					shift_x3 <= shift_x3 + 1'b1;
				end
				
				INC_Y:
				begin
					shift_y <= shift_y - 1'b1;
				end
				
				RST_VALS:
				begin
					shift_x1 <= 4'd0;
					shift_x2 <= 4'd0;
					shift_x3 <= 4'd0;
					shift_count1 <= 4'd0;
					shift_count2 <= 4'd0;
				end
				
				INC_SCORE:
				begin
					case(rows_cleared)
						3'd1: score <= score + level;
						3'd2: score <= score + (level * 3);
						3'd3: score <= score + (level * 9);
						3'd4: score <= score + (level * 27);
						default score <= score;
					endcase
				end
				
				INC_LEVEL:
				begin
					if (score >= 15'd75 * level) begin
						level <= level + 1'b1;
						speed <= speed - (28'd1800000 * level);
					end
				end
				
				IS_GAME_OVER:
				begin
					 if (game_over == 1'b0) begin
						  do_drop_block <= 1'b1;
					 end
				end
			endcase
		end
	end

endmodule
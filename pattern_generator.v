module pattern_generator (
	input clk,
	input rst,
    input [9:0] x,
    input [9:0] y,
    input active,
    input [3:0] grid_x,
    input [4:0] grid_y,
	 input [199:0] board,
	 input rotate,
	 input block_landed,
	 input game_over,
    output reg  [7:0] r,
    output reg  [7:0] g,
    output reg  [7:0] b,
	 output reg [3:0] x0,
	 output reg [3:0] x1,
	 output reg [3:0] x2,
	 output reg [3:0] x3,
	 output reg [4:0] y0,
	 output reg [4:0] y1,
	 output reg [4:0] y2,
	 output reg [4:0] y3
);

	wire block;
	wire [2:0] wire_block_length;
	wire [2:0] wire_block_height;
	reg [2:0] block_length;
	reg [2:0] block_height;

	wire [7:0] block_r;
	wire [7:0] block_g;
	wire [7:0] block_b;

	wire [2:0] wire_block_type;
	reg [2:0] block_type;

	wire [1:0] b0_dx, b0_dy, b1_dx, b1_dy, b2_dx, b2_dy, b3_dx, b3_dy;

	reg random_en;

	random random_block(clk, rst, random_en, wire_block_type);

	block_selector select_block (
		.block_type(block_type),
		.x(x),
		.y(y),
		.grid_x(grid_x),
		.grid_y(grid_y),
		.rotate_en(wire_rotate_en),
		.block(block),
		.block_length(wire_block_length),
		.block_height(wire_block_height),
		.r(block_r),
		.g(block_g),
		.b(block_b),
		.b0_dx(b0_dx),
		.b0_dy(b0_dy),
		.b1_dx(b1_dx),
		.b1_dy(b1_dy),
		.b2_dx(b2_dx),
		.b2_dy(b2_dy),
		.b3_dx(b3_dx),
		.b3_dy(b3_dy)
	);

	// Board boundaries
	parameter BOARD_X_START = 220;
	parameter BOARD_X_END = 419;
	parameter BOARD_Y_START = 40;
	parameter BOARD_Y_END = 439;

	wire in_board = (x >= BOARD_X_START && x <= BOARD_X_END && 
							y >= BOARD_Y_START && y <= BOARD_Y_END);


	reg is_block_selected;

	reg [1:0] rotate_en;
	wire [1:0] wire_rotate_en;
	assign wire_rotate_en = rotate_en;

	 // Calculate absolute grid positions for all 4 blocks
	always @ (*)
	begin
		x0 = grid_x + b0_dx;
		x1 = grid_x + b1_dx;
		x2 = grid_x + b2_dx;
		x3 = grid_x + b3_dx;
		y0 = grid_y + b0_dy;
		y1 = grid_y + b1_dy;
		y2 = grid_y + b2_dy;
		y3 = grid_y + b3_dy;
	end

	always @ (posedge clk or negedge rst)
	begin
		if (rst == 1'b0) begin
			random_en <= 1'b0;
			is_block_selected <= 1'b0;
			rotate_en <= 2'b00;
		end else begin
			if (is_block_selected == 1'b0 && game_over == 1'b0) begin
				random_en <= 1'b1;
				is_block_selected <= 1'b1;
			end else begin
				random_en <= 1'b0;
			end
			
			if (rotate == 1'b1 && game_over == 1'b0) begin
				if ((grid_x + block_height <= 10) && (grid_y + block_length <= 20) && (block_landed == 1'b0)) begin
					if (rotate_en == 2'b11)
						rotate_en <= 2'b00;
					else
						rotate_en <= rotate_en + 2'b01;
				end
			end
			
			if (block_landed == 1'b1) begin
				is_block_selected <= 1'b0;
			end
			
		end
	end

	wire [3:0] cell_x = (x - BOARD_X_START) / 20;
	wire [4:0] cell_y = (y - BOARD_Y_START) / 20;
	wire in_locked_block = in_board && board[cell_y * 10 + cell_x];
							
	always @ (*)
	begin
		if (!active) begin
			r = 8'h00; g = 8'h00; b = 8'h00; // Blanking interval
		end else if (block) begin
			r = block_r; g = block_g; b = block_b; // Draw Block
		end else if (in_locked_block) begin
			r = 8'hFF; g = 8'hFF; b = 8'hFF; // Draw Locked Blocks
		end else if (in_board) begin
			r = 8'h33; g = 8'h33; b = 8'h33; // Draw Dark Gray Board
		end else begin
			r = 8'hAA; g = 8'hAA; b = 8'hAA; // Draw Light Gray Background
		end
			block_length = wire_block_length;
			block_height = wire_block_height;
			block_type = wire_block_type;
			
	end


	endmodule
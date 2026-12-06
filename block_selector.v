module block_selector (
	input [2:0] block_type,
	input [9:0] x,
   input [9:0] y,
   input [3:0] grid_x,
   input [4:0] grid_y,
	input [1:0] rotate_en,
	output reg block,
	output reg [2:0] block_length,
	output reg [2:0] block_height,
	output reg  [7:0] r,
   output reg  [7:0] g,
   output reg  [7:0] b,
	output reg [1:0] b0_dx,
	output reg [1:0] b0_dy,
	output reg [1:0] b1_dx,
	output reg [1:0] b1_dy,
	output reg [1:0] b2_dx,
	output reg [1:0] b2_dy,
	output reg [1:0] b3_dx,
	output reg [1:0] b3_dy
);

	// Board Boundaries
	parameter BOARD_X_START = 220;
	parameter BOARD_X_END = 419;
	parameter BOARD_Y_START = 40;
	parameter BOARD_Y_END = 439;

	// O (Square Piece)
	wire [9:0] o_pixel_x = BOARD_X_START + (grid_x * 20);
	wire [9:0] o_pixel_y = BOARD_Y_START + (grid_y * 20);
	wire o_block = (x >= o_pixel_x && x < o_pixel_x + 40 && y >= o_pixel_y && y < o_pixel_y + 40);
	wire [2:0] o_length = 3'd2;
	wire [2:0] o_height = 3'd2;

	// I (Straight Piece)
	wire [9:0] i_pixel_x = BOARD_X_START + (grid_x * 20);
	wire [9:0] i_pixel_y = BOARD_Y_START + (grid_y * 20);
	reg i_block;
	wire [2:0] i_length = 3'd1;
	wire [2:0] i_height = 3'd4;

	// J (Left Hook Piece)
	wire [9:0] j_pixel_x = BOARD_X_START + (grid_x * 20);
	wire [9:0] j_pixel_y = BOARD_Y_START + (grid_y * 20);
	reg j_b0;
	reg j_b1;
	wire j_block = j_b0 | j_b1;
	wire [2:0] j_length = 3'd2;
	wire [2:0] j_height = 3'd3;

	// L (Right Hook Piece)
	wire [9:0] l_pixel_x = BOARD_X_START + (grid_x * 20);
	wire [9:0] l_pixel_y = BOARD_Y_START + (grid_y * 20);
	reg l_b0;
	reg l_b1;	
	wire l_block = l_b0 | l_b1;	
	wire [2:0] l_length = 3'd2;
	wire [2:0] l_height = 3'd3;

	// S (Right Snake Piece)
	wire [9:0] s_pixel_x = BOARD_X_START + (grid_x * 20);
	wire [9:0] s_pixel_y = BOARD_Y_START + (grid_y * 20);
	reg s_b0;
	reg s_b1;				
	wire s_block;
	assign s_block = s_b0 | s_b1;				
	wire [2:0] s_length = 3'd3;
	wire [2:0] s_height = 3'd2;

	// Z (Left Snake Piece)
	wire [9:0] z_pixel_x = BOARD_X_START + (grid_x * 20);
	wire [9:0] z_pixel_y = BOARD_Y_START + (grid_y * 20);
	reg z_b0;
	reg z_b1;		
	wire z_block = z_b0 | z_b1;			
	wire [2:0] z_length = 3'd3;
	wire [2:0] z_height = 3'd2;

	// T (T Piece)
	wire [9:0] t_pixel_x = BOARD_X_START + (grid_x * 20);
	wire [9:0] t_pixel_y = BOARD_Y_START + (grid_y * 20);
	reg t_b0;
	reg t_b1;	
	wire t_block = t_b0 | t_b1;			
	wire [2:0] t_length = 3'd3;
	wire [2:0] t_height = 3'd2;

	always @ (*)
	begin
		case(block_type)
			3'b000: begin
						block = o_block;
						block_length = o_length;
						block_height = o_height;
						r = 8'hFF;
						g = 8'hFF;
						b = 8'h00;
						b0_dx = 0;
						b0_dy = 0;
						b1_dx = 1;
						b1_dy = 0;
						b2_dx = 0;
						b2_dy = 1;
						b3_dx = 1;
						b3_dy = 1;
						end
			3'b001: begin
						if (rotate_en % 2 == 1'b1) begin
							block_height = i_length;
							block_length = i_height;
							i_block = (y >= i_pixel_y && y < i_pixel_y + 20 && x >= i_pixel_x && x < i_pixel_x + 80);
							b0_dx = 0;
							b0_dy = 0;
							b1_dx = 1;
							b1_dy = 0;
							b2_dx = 2;
							b2_dy = 0;
							b3_dx = 3;
							b3_dy = 0;
						end else begin
							block_length = i_length;
							block_height = i_height;
							i_block = (x >= i_pixel_x && x < i_pixel_x + 20 && y >= i_pixel_y && y < i_pixel_y + 80);
							b0_dx = 0;
							b0_dy = 0;
							b1_dx = 0;
							b1_dy = 1;
							b2_dx = 0;
							b2_dy = 2;
							b3_dx = 0;
							b3_dy = 3;
						end
						block = i_block;
						r = 8'h00;
						g = 8'hFF;
						b = 8'hFF;
						end
			3'b010: begin
						if (rotate_en == 2'b11) begin
							block_height = j_length;
							block_length = j_height;
							j_b0 = (x >= j_pixel_x && x < j_pixel_x + 60 && y >= j_pixel_y && y < j_pixel_y + 20);
							j_b1 = (x >= j_pixel_x + 40 && x < j_pixel_x + 60 && y >= j_pixel_y + 20 && y < j_pixel_y + 40);
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 1;
							b1_dy = 0;
							b2_dx = 2;
							b2_dy = 0;
							b3_dx = 2;
							b3_dy = 1;
						end else if (rotate_en == 2'b10) begin
							block_height = j_height;
							block_length = j_length;
							j_b0 = (x >= j_pixel_x && x < j_pixel_x + 40 && y >= j_pixel_y && y < j_pixel_y + 20);
							j_b1 = (x >= j_pixel_x && x < j_pixel_x + 20 && y >= j_pixel_y && y < j_pixel_y + 60);
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 0;
							b1_dy = 1;
							b2_dx = 0;
							b2_dy = 2;
							b3_dx = 1;
							b3_dy = 0;
						end else if (rotate_en == 2'b01) begin
							block_height = j_length;
							block_length = j_height;
							j_b0 = (x >= j_pixel_x && x < j_pixel_x + 20 && y >= j_pixel_y && y < j_pixel_y + 20);
							j_b1 = (x >= j_pixel_x && x < j_pixel_x + 60 && y >= j_pixel_y + 20 && y < j_pixel_y + 40);
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 0;
							b1_dy = 1;
							b2_dx = 1;
							b2_dy = 1;
							b3_dx = 2;
							b3_dy = 1;
						end else begin
							block_height = j_height;
							block_length = j_length;
							j_b0 = (x >= j_pixel_x && x < j_pixel_x + 40 && y >= j_pixel_y + 40 && y < j_pixel_y + 60);
							j_b1 = (x >= j_pixel_x + 20 && x < j_pixel_x + 40 && y >= j_pixel_y && y < j_pixel_y + 60);
							b0_dx = 1; 
							b0_dy = 0;
							b1_dx = 1;
							b1_dy = 1;
							b2_dx = 1;
							b2_dy = 2;
							b3_dx = 0;
							b3_dy = 2;
						end
						block = j_block;
						r = 8'h00;
						g = 8'h00;
						b = 8'hFF;
						end
			3'b011: begin
						if (rotate_en == 2'b11) begin
							block_height = l_length;
							block_length = l_height;
							l_b0 = (x >= l_pixel_x + 40 && x < l_pixel_x + 60 && y >= l_pixel_y && y < l_pixel_y + 20);
							l_b1 = (x >= l_pixel_x && x < l_pixel_x + 60 && y >= l_pixel_y + 20 && y < l_pixel_y + 40);
							b0_dx = 0; 
							b0_dy = 1;
							b1_dx = 1;
							b1_dy = 1;
							b2_dx = 2;
							b2_dy = 1;
							b3_dx = 2;
							b3_dy = 0;
						end else if (rotate_en == 2'b10) begin
							block_height = l_height;
							block_length = l_length;
							l_b0 = (x >= l_pixel_x && x < l_pixel_x + 20 && y >= l_pixel_y && y < l_pixel_y + 20);
							l_b1 = (x >= l_pixel_x + 20 && x < l_pixel_x + 40 && y >= l_pixel_y && y < l_pixel_y + 60);
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 1;
							b1_dy = 0;
							b2_dx = 1;
							b2_dy = 1;
							b3_dx = 1;
							b3_dy = 2;	
						end else if (rotate_en == 2'b01) begin
							block_height = l_length;
							block_length = l_height;
							l_b0 = (x >= l_pixel_x && x < l_pixel_x + 60 && y >= l_pixel_y && y < l_pixel_y + 20);
							l_b1 = (x >= l_pixel_x && x < l_pixel_x + 20 && y >= l_pixel_y + 20 && y < l_pixel_y + 40);
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 1;
							b1_dy = 0;
							b2_dx = 2;
							b2_dy = 0;
							b3_dx = 0;
							b3_dy = 1;
						end else begin
							block_height = l_height;
							block_length = l_length;
							l_b0 = (x >= l_pixel_x && x < l_pixel_x + 40 && y >= l_pixel_y + 40 && y < l_pixel_y + 60);
							l_b1 = (x >= l_pixel_x && x < l_pixel_x + 20 && y >= l_pixel_y && y < l_pixel_y + 60);
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 0;
							b1_dy = 1;
							b2_dx = 0;
							b2_dy = 2;
							b3_dx = 1;
							b3_dy = 2;
						end
						block = l_block;
						r = 8'hFF;
						g = 8'hA5;
						b = 8'h00;
						end
			3'b100: begin
						if (rotate_en % 2 == 1'b1) begin
							block_height = s_length;
							block_length = s_height;
							s_b0 = (x >= s_pixel_x && x < s_pixel_x + 20 && y >= s_pixel_y && y < s_pixel_y + 40);
							s_b1 = (x >= s_pixel_x + 20 && x < s_pixel_x + 40 && y >= s_pixel_y + 20 && y < s_pixel_y + 60);
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 0;
							b1_dy = 1;
							b2_dx = 1;
							b2_dy = 1;
							b3_dx = 1;
							b3_dy = 2;
						end else begin
							block_length = s_length;
							block_height = s_height;
							s_b0 = (x >= s_pixel_x + 20 && x < s_pixel_x + 60 && y >= s_pixel_y && y < s_pixel_y + 20);
							s_b1 = (x >= s_pixel_x && x < s_pixel_x + 40 && y >= s_pixel_y + 20 && y < s_pixel_y + 40);
							b0_dx = 0; 
							b0_dy = 1;
							b1_dx = 1;
							b1_dy = 1;
							b2_dx = 1;
							b2_dy = 0;
							b3_dx = 2;
							b3_dy = 0;
						end
						block = s_block;
						r = 8'h00;
						g = 8'hFF;
						b = 8'h00;
						end
			3'b101: begin
						if (rotate_en % 2 == 1'b1) begin
							block_height = z_length;
							block_length = z_height;
							z_b0 = (y >= z_pixel_y + 20 && y < z_pixel_y + 60 && x >= z_pixel_x && x < z_pixel_x + 20);
							z_b1 = (y >= z_pixel_y && y < z_pixel_y + 40 && x >= z_pixel_x + 20 && x < z_pixel_x + 40);
							b0_dx = 1; 
							b0_dy = 0;
							b1_dx = 0;
							b1_dy = 1;
							b2_dx = 1;
							b2_dy = 1;
							b3_dx = 0;
							b3_dy = 2;
						end else begin
							block_length = z_length;
							block_height = z_height;
							z_b0 = (x >= z_pixel_x + 20 && x < z_pixel_x + 60 && y >= z_pixel_y + 20 && y < z_pixel_y + 40);
							z_b1 = (x >= z_pixel_x && x < z_pixel_x + 40 && y >= z_pixel_y && y < z_pixel_y + 20);
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 1;
							b1_dy = 1;
							b2_dx = 1;
							b2_dy = 0;
							b3_dx = 2;
							b3_dy = 1;
						end
						block = z_block;
						r = 8'hFF;
						g = 8'h00;
						b = 8'h00;
						end
			3'b110: begin
						if (rotate_en == 2'b11) begin
							block_height = t_length;
							block_length = t_height;
							t_b0 = (x >= t_pixel_x + 20 && x < t_pixel_x + 40 && y >= t_pixel_y + 20 && y < t_pixel_y + 40);
							t_b1 = (x >= t_pixel_x && x < t_pixel_x + 20 && y >= t_pixel_y && y < t_pixel_y + 60);
							b0_dx = 1; 
							b0_dy = 1;
							b1_dx = 0;
							b1_dy = 0;
							b2_dx = 0;
							b2_dy = 1;
							b3_dx = 0;
							b3_dy = 2;
						end else if (rotate_en == 2'b10) begin
							block_height = t_height;
							block_length = t_length;
							t_b0 = (x >= t_pixel_x && x < t_pixel_x + 60 && y >= t_pixel_y + 20 && y < t_pixel_y + 40);
							t_b1 = (x >= t_pixel_x + 20 && x < t_pixel_x + 40 && y >= t_pixel_y && y < t_pixel_y + 20);
							b0_dx = 0; 
							b0_dy = 1;
							b1_dx = 1;
							b1_dy = 1;
							b2_dx = 2;
							b2_dy = 1;
							b3_dx = 1;
							b3_dy = 0;
						end else if (rotate_en == 2'b01) begin
							block_height = t_length;
							block_length = t_height;
							t_b0 = (x >= t_pixel_x && x < t_pixel_x + 20 && y >= t_pixel_y + 20 && y < t_pixel_y + 40);
							t_b1 = (x >= t_pixel_x + 20 && x < t_pixel_x + 40 && y >= t_pixel_y && y < t_pixel_y + 60);
							b0_dx = 0; 
							b0_dy = 1;
							b1_dx = 1;
							b1_dy = 0;
							b2_dx = 1;
							b2_dy = 1;
							b3_dx = 1;
							b3_dy = 2;
						end else begin
							block_height = t_height;
							block_length = t_length;
							t_b0 = (x >= t_pixel_x && x < t_pixel_x + 60 && y >= t_pixel_y && y < t_pixel_y + 20);
							t_b1 = (x >= t_pixel_x + 20 && x < t_pixel_x + 40 && y >= t_pixel_y + 20 && y < t_pixel_y + 40);
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 1;
							b1_dy = 0;
							b2_dx = 2;
							b2_dy = 0;
							b3_dx = 1;
							b3_dy = 1;		
						end
						block = t_block;
						r = 8'hFF;
						g = 8'h00;
						b = 8'hFF;
						end
			default: begin
							block = 0;
							block_length = 0;
							block_height = 0;
							r = 8'h00;
							g = 8'h00;
							b = 8'h00;
							b0_dx = 0; 
							b0_dy = 0;
							b1_dx = 0;
							b1_dy = 0;
							b2_dx = 0;
							b2_dy = 0;
							b3_dx = 0;
							b3_dy = 0;
						end
		endcase
	end

endmodule
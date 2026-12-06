module game_controller (
    input clk,
	 input rst,
    input btn_left,
    input btn_right,
	 input fast_SW,
	 input do_drop_block,
	 input [7:0]level,
	 input [27:0]speed,
	 input [3:0] x0,
	 input [3:0] x1,
	 input [3:0] x2,
	 input [3:0] x3,
	 input [4:0] y0,
	 input [4:0] y1,
	 input [4:0] y2,
	 input [4:0] y3,
	 input [199:0] board,
    output reg [3:0] grid_x, // 0 to 9
    output reg [4:0] grid_y,  // 0 to 19
	 output reg block_landed,
	 output reg game_over
);
	 
reg [27:0] count;
reg [27:0] output_speed;

reg init; // ensures falling piece starts from top of board

wire can_move_down = (y0 < 19) && !board[(y0 + 1)*10 + x0] &&
                         (y1 < 19) && !board[(y1 + 1)*10 + x1] &&
                         (y2 < 19) && !board[(y2 + 1)*10 + x2] &&
                         (y3 < 19) && !board[(y3 + 1)*10 + x3];

    wire can_move_left = (x0 > 0) && !board[y0*10 + (x0 - 1)] &&
                         (x1 > 0) && !board[y1*10 + (x1 - 1)] &&
                         (x2 > 0) && !board[y2*10 + (x2 - 1)] &&
                         (x3 > 0) && !board[y3*10 + (x3 - 1)];

    wire can_move_right = (x0 < 9) && !board[y0*10 + (x0 + 1)] &&
                          (x1 < 9) && !board[y1*10 + (x1 + 1)] &&
                          (x2 < 9) && !board[y2*10 + (x2 + 1)] &&
                          (x3 < 9) && !board[y3*10 + (x3 + 1)];
	 
always @(posedge clk or negedge rst)
begin
	if (rst == 1'b0) begin
		grid_x <= 4;
		grid_y <= 0;
		count <= 28'd0;
		block_landed <= 1'b0;
		init <= 1'b1;
		game_over <= 1'b0;
	end
	else begin
		if (do_drop_block == 1'b1) begin
			if (block_landed == 1'b0) begin
				if (count >= output_speed && can_move_down) begin
					if (init == 1'b1)
						init <= 1'b0;
					else
						grid_y <= grid_y + 1;
					count <= 28'd0;
				end else begin
					count <= count + 1'b1;
				end
				if (btn_left && can_move_left)
					grid_x <= grid_x - 1;
						
				if (btn_right && can_move_right)
					grid_x <= grid_x + 1;
				
				//check game over
				if (board[y0*10 + x0] == 1'b1 ||
					board[y1*10 + x1] == 1'b1 ||
					board[y2*10 + x2] == 1'b1 ||
					board[y3*10 + x3] == 1'b1)
					game_over <= 1'b1;
				
				if (!can_move_down) begin
					if (count < output_speed)
						count <= count + 1'b1;
					else 
						block_landed <= 1'b1;
				end
			end
			else begin
				block_landed <= 1'b0;
				grid_x <= 4;
				grid_y <= 0;
				init <= 1'b1;
			end
		end
	end
end
	 
/*
always @ (*)
begin
	if (fast_SW == 1'b1)
		speed = 28'd4000000;
	else
		speed = 28'd30000000;
end
*/

always @ (*)
begin
	if (fast_SW == 1'b1)
		output_speed = speed / 8;
	else
		output_speed = speed;
end
	
endmodule
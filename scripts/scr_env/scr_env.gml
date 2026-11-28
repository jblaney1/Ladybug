/*
* Author: Josh Blaney
* Date: 11/24/2026
* 
* Description:
* 
*
* Functions:
* - grid_eval_acts_classic(col, row)
* - 
*
* Dependencies
*
*/


/*
* grid_eval_acts_classic(col, row)
* Evaluates what actions can be performed by 
* an npc in the given grid position. Because
* the classic game did not allow the npc's to
* perform actions, this function always returns
* an empty array.
*
* inputs:
* - col (int): The npc's current column
* - row (int): The npc's current row
* outputs:
* - (array): The array of actions.
*/
function grid_eval_acts_classic(col, row){
	return [];
}


/*
* grid_eval_walls(row, col, offset)
* 
* 
*
* inputs:
* - row    (int) :
* - col    (int) :
* - offset (real):
* outputs:
* - (array): 
*/
function grid_eval_walls(row, col, offset){
	return [check_for_wall(col, row - offset),	// Wall Up?
			check_for_wall(col, row + offset),	// Wall Down?
			check_for_wall(col - offset, row),	// Wall Left?
			check_for_wall(col + offset, row)];	// Wall Right?
}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function grid_update_acts(){
	
}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function grid_update_dirs(grid, wall_x, wall_y){

	var rows = array_length(grid.rows);
	var cols = array_length(grid.cols);
	var row = convert_xy_to_row_col(wall_y - grid.offs, grid.rows, grid.offs);
	var col = convert_xy_to_row_col(wall_x - grid.offs, grid.cols, grid.offs);
	
	var index = row * cols + col;
	grid.dirs[index]			= grid_eval_walls(grid.rows[row]  , grid.cols[col]  , grid.offs);
	grid.dirs[index + 1]		= grid_eval_walls(grid.rows[row]  , grid.cols[col+1], grid.offs);
	grid.dirs[index + cols]		= grid_eval_walls(grid.rows[row+1], grid.cols[col]  , grid.offs);
	grid.dirs[index + cols + 1]	= grid_eval_walls(grid.rows[row+1], grid.cols[col+1], grid.offs);
}


/*
* 
* 
* grid[0] -> Boolean wall up?
* grid[1] -> Boolean wall down?
* grid[2] -> boolean wall left?
* grid[3] -> boolean wall right?
* grid[4] -> npc actions
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function maze_build_grid(maze_struct){
	var row, col;
	var grid_dir = array_create(4, 0);
	var grid = {
		acts: array_create(maze_struct.count_actions, 0),
		dirs: array_create(maze_struct.rows * maze_struct.cols, []),
		rows: array_create(maze_struct.rows),
		cols: array_create(maze_struct.cols),
		offs: maze_struct.grid_offset
		};
	

	// Initialize grid with arrays of blocking actions
	for (var i = 0; i < maze_struct.rows; i++){
		grid.rows[i] = convert_index_row_col(i, maze_struct.grid_origin_y, maze_struct.offset_sprite);	
	}
	
	for (var i = 0; i < maze_struct.cols; i++){
		grid.cols[i] = convert_index_row_col(i, maze_struct.grid_origin_x, maze_struct.offset_sprite);
	}
	
	// Check for walls around the grid positions and unblock actions
	for (var i = 0; i < maze_struct.rows; i++){
		var index_offset = i * maze_struct.cols;
		for (var j = 0; j <	maze_struct.cols; j++){
			grid.dirs[index_offset + j] = grid_eval_walls(grid.rows[i], grid.cols[j], grid.offs);
			grid.acts[index_offset + j] = maze_struct.grid_act_eval_func(grid.cols[j], grid.rows[i]);
		}
	}
	
	return grid;
}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function maze_reset_classic(player){
	// Reset NPC Chasers
	for(var i = 0; i < self.npc_count_chasers; i++){
		instance_destroy(self.env.npc[i]);
		self.env.npc[i] = setup_npc_chaser(self.npc_struct);
	}
	
	// Reset Timer
	self.current_timer = -1;
	timer_reset(self.env.timer);
	
	// Reset Banner
	for (var i = 0; i < array_length(self.env.banner.multiplier)/2; i++){
		maze_set_banner_instance_alpha(self.env.banner, "multiplier", 2*i, (player.player_multiplier_index > i) ? 1 : 0.25);
	}
	
	for (var i = 0; i < array_length(self.env.banner.extra); i++){
		maze_set_banner_instance_alpha(self.env.banner, "extra", i, (player.player_extra[i]) ? 1 : 0.25);
	}
	
	for (var i = 0; i < array_length(self.env.banner.harvest); i++){
		maze_set_banner_instance_alpha(self.env.banner, "harvest", i, (player.player_harvest[i]) ? 1 : 0.25);
	}
	
	self.score_multiplier_index = 2;
	self.alarm[2] = 1;
	self.alarm[3] = 1;
}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function maze_set_banner_instance_alpha(banner, banner_section, section_index, alpha){
	banner[$ banner_section][section_index].image_alpha = alpha;
	if (banner_section == "multiplier"){
		banner[$ banner_section][section_index+1].image_alpha = alpha;
	}
}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function timer_reset(instances_timer){
	for (var i = 0; i < array_length(instances_timer); i++){
		instances_timer[i].image_speed = 0;
		instances_timer[i].image_index = 0;
	}	
}
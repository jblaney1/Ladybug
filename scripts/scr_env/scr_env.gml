/*
* Author: Josh Blaney
* Year: 2026
* 
* Description:
* Provides functionality for creating the maze grid, alterting
* the maze grid, and changing the maze state.
*
* Functions:
* - grid_eval_acts_classic(col, row)
* - grid_eval_walls(row, col, offset)
* - grid_update_acts()
* - grid_update_dirs(grid, gate_x, gate_y)
* - maze_build_grid(maze_struct)
* - maze_reset_classic(calling_obj, player)
* - maze_set_banner_instance_alpha(banner, banner_section, section_index, alpha)
* - timer_reset(instances_timer)
*
* Dependencies
*
*/


/**
* Evaluates what actions can be performed by an npc in the given grid position. Because the classic game did not allow the npc's to perform actions, this function always returns an empty array.
*
* @arg    {int  } col | The npc's current column
* @arg    {int  } row | The npc's current row
* @return {array}     | The array of actions
*/
function grid_eval_acts_classic(col, row){
	return [];
}


/**
* Uses the check_for_wall function to evaluate if a wall is either up, down, left, or right (by a specified offset) of the current row/col position.
*
* @arg    {int } row    | The y pos to check represented as a row index
* @arg    {int } col    | The x pos to check represented as a col index
* @arg    {real} offset | The distance to check for a wall at
* @return {array}       | One boolean for each dir, with true representing a wall.
*/
function grid_eval_walls(row, col, offset){
	return [check_for_wall(col, row - offset),	// Wall Up?
			check_for_wall(col, row + offset),	// Wall Down?
			check_for_wall(col - offset, row),	// Wall Left?
			check_for_wall(col + offset, row)];	// Wall Right?
}


/**
* A function to change what actions are available at grid positions
* 
* @arg {}  | 
*/
function grid_update_acts(){
	
}


/**
* In place updates the dir grid in the global grid struct to account for changes in wall position. This function is called when a gate flips, so this function checks for new wall updates in the four grid positions that surround the gate. 
*
* @arg {struct} grid   | The grid structure to update, must have dirs
* @arg {real  } gate_x | The x pos of the gate
* @arg {real  } gate_y | The y pos of the gate
*/
function grid_update_dirs_gate(grid, gate_x, gate_y){

	var rows = array_length(grid.rows);
	var cols = array_length(grid.cols);
	var row = convert_xy_to_row_col(gate_y - grid.offs, grid.rows, grid.offs);
	var col = convert_xy_to_row_col(gate_x - grid.offs, grid.cols, grid.offs);
	
	var index = row * cols + col;
	grid.dirs[index           ]	= grid_eval_walls(grid.rows[row  ], grid.cols[col  ], grid.offs);
	grid.dirs[index + 1       ]	= grid_eval_walls(grid.rows[row  ], grid.cols[col+1], grid.offs);
	grid.dirs[index + cols    ] = grid_eval_walls(grid.rows[row+1], grid.cols[col  ], grid.offs);
	grid.dirs[index + cols + 1]	= grid_eval_walls(grid.rows[row+1], grid.cols[col+1], grid.offs);
}


/**
* Populates the grid structure with available NPC actions, wall positions, row positions, column positions, and  the offset from a grid center to the walls surrounding the position.
*
* @arg    {struct} maze_struct | The maze to construct a grid for
* @return {struct} grid        | The constructed grid for this maze
*/
function maze_build_grid(maze_struct){
	var row, col;
	var grid_dir = array_create(4, 0);
	var grid = {
		acts: array_create(maze_struct.count_actions, 0),				// Special NPC actions allowed in specific squares
		dirs: array_create(maze_struct.rows * maze_struct.cols, []),	// SoA with each array representing the walls around that pos
		rows: array_create(maze_struct.rows),							// Array of y positions for each row index
		cols: array_create(maze_struct.cols),							// Array of x positions for each col index
		offs: maze_struct.grid_offset									// Real offset from rail center to grid edge
		};
	
	var len = array_length(grid.dirs);

	// Populate the dirs structure with arrays of blocking actions.
	for (var i = 0; i < len; i++){
		grid.dirs[i] = array_create(4,0);
	}

	// Find the x and y positions for each row and column index
	for (var i = 0; i < maze_struct.cols; i++){
		grid.cols[i] = convert_index_row_col(i, maze_struct.grid_origin_x, maze_struct.offset_sprite);
	}
	
	for (var i = 0; i < maze_struct.rows; i++){
		grid.rows[i] = convert_index_row_col(i, maze_struct.grid_origin_y, maze_struct.offset_sprite);	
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


/**
* Resets the maze environment, npc and timer, and sets the banner variables based on the provided player object.
*
* @arg {obj} calling_obj | The controlling object that called the function
* @arg {obj} player      | The active player to use for banner flags
*/
function maze_reset_classic(calling_obj, player){
	// Reset NPC Chasers
	for(var i = 0; i < calling_obj.npc_count_chasers; i++){
		instance_destroy(calling_obj.env.npc[i]);
		calling_obj.env.npc[i] = setup_npc_chaser(calling_obj.npc_struct);
	}
	
	// Reset Banner
	for (var i = 0; i < array_length(calling_obj.env.banner.multiplier)/2; i++){
		maze_set_banner_instance_alpha(calling_obj.env.banner, "multiplier", 2*i, (player.player_multiplier_index > i) ? 1 : 0.25);
	}
	
	for (var i = 0; i < array_length(calling_obj.env.banner.extra); i++){
		maze_set_banner_instance_alpha(calling_obj.env.banner, "extra", i, (player.player_extra[i]) ? 1 : 0.25);
	}
	
	for (var i = 0; i < array_length(calling_obj.env.banner.harvest); i++){
		maze_set_banner_instance_alpha(calling_obj.env.banner, "harvest", i, (player.player_harvest[i]) ? 1 : 0.25);
	}
	
	// Reset Veggie state
	if(instance_exists(calling_obj.env.veggie)){
		instance_destroy(calling_obj.env.veggie);
	}
	
	// Reset Timer
	calling_obj.current_timer = -1;
	timer_reset(calling_obj.env.timer);
	calling_obj.alarm[2] = 1;
	
	// Reset Score Multiplier
	calling_obj.score_multiplier_index = 2;
	calling_obj.alarm[3] = 1;
}


/**
* Sets a banner obj's image alpha. For letters, only one alpha is changed but for multipliers two objects, the x and the number, need to be changed.
*
* @arg {struct} banner         | The banner struct from an env struct
* @arg {string} banner_section | The name of the section to be modified
* @arg {int   } section_index  | The index of the instance to change
* @arg {real  } alpha          | The alpha to set for the instance's image
*/
function maze_set_banner_instance_alpha(banner, banner_section, section_index, alpha){
	banner[$ banner_section][section_index].image_alpha = alpha;
	
	if (banner_section == "multiplier"){
		banner[$ banner_section][section_index+1].image_alpha = alpha;
	}
}


/**
* Resets the image index and speed of all instances in the timer array to their default values, 0.
* 
* @arg {array} instances_timer | An array of timer obj instances
*/
function timer_reset(instances_timer){
	var len = array_length(instances_timer);
	
	for (var i = 0; i < len; i++){
		instances_timer[i].image_speed = 0;
		instances_timer[i].image_index = 0;
	}	
}
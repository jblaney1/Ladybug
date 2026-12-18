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
* Controls the classic boarder events, running the timer along the boarder, releasing npc chasers, and creating veggies.
*
*/
function boader_event_classic(){
	
	if (self.current_timer == array_length(self.env.timer)-1) {
		self.current_timer = 0;
		timer_reset(self.env.timer);
	
		var count = 0;
		while (count < self.npc_count_chasers && self.env.npc[self.npc_chaser_index].moveable){
			count++;
			self.npc_chaser_index = (self.npc_chaser_index + 1) % self.npc_count_chasers;
		}
		
		count++;
		if (!self.env.npc[self.npc_chaser_index].moveable){
			self.env.npc[self.npc_chaser_index].moveable = true;
			
			if (count >= self.npc_count_chasers - 1){
				if (!instance_exists(self.env.veggie)){
					self.env.veggie = setup_items_veggie(self.items_struct.veggie_sprites[self.player_level%self.items_struct.veggie_sprite_count],
					                                     self.items_struct.reserved_pos[0],
														 self.items_struct.veggie_image_alpha,
														 self.items_struct.instance_layer);
				}
			}
			else {
				if(instance_exists(self.env.veggie)){
					instance_destroy(self.env.veggie);
				}
			}	
		}
	}
	else{
		self.current_timer += 1;
	}

	self.env.timer[self.current_timer].image_speed = (self.player_level + 1) * self.timer_speed_multiplier;	
}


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
* Uses the place_meeting(x, y, obj) function to evaluate if a wall is either up, down, left, or right (by a specified offset) of the current row/col position.
*
* @arg    {int } pos_x  | The y pos to check represented as a row index
* @arg    {int } pos_y  | The x pos to check represented as a col index
* @arg    {real} offset | The distance to check for a wall at
* @arg    {obj } obj    | The object to check for, default is obj_wall
* @return {array}       | One boolean for each dir, with true representing a wall.
*/
function grid_eval_walls(pos_x, pos_y, offset, obj=obj_wall){
	return [position_meeting(pos_x         , pos_y - offset, obj),		// Wall Up?
			position_meeting(pos_x         , pos_y + offset, obj),		// Wall Down?
			position_meeting(pos_x - offset, pos_y         , obj),		// Wall Left?
			position_meeting(pos_x + offset, pos_y         , obj)];	    // Wall Right?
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

	var grid_offset = global.offset_sprite / 2;
	var row = convert_xy_to_row_col(gate_y - grid_offset, grid.rows, grid_offset);
	var col = convert_xy_to_row_col(gate_x - grid_offset, grid.cols, grid_offset);
	
	var index = row * global.cols + col;
	grid.dirs[index                  ] = grid_eval_walls(grid.cols[col  ], grid.rows[row  ], grid_offset);
	grid.dirs[index + 1              ] = grid_eval_walls(grid.cols[col+1], grid.rows[row  ], grid_offset);
	grid.dirs[index + global.cols    ] = grid_eval_walls(grid.cols[col  ], grid.rows[row+1], grid_offset);
	grid.dirs[index + global.cols + 1] = grid_eval_walls(grid.cols[col+1], grid.rows[row+1], grid_offset);
}


/**
* Populates the grid structure with available NPC actions, wall positions, row positions, column positions, and  the offset from a grid center to the walls surrounding the position.
*
* @arg    {struct} struct | The maze to construct a grid for
* @return {struct} grid   | The constructed grid for this maze
*/
function maze_build_grid(struct){
	var grid = {
		acts: array_create(struct.count_actions, 0),		// Special NPC actions allowed in specific squares
		dirs: array_create(global.rows * global.cols, []),	// SoA with each array representing the walls around that pos
		rows: array_create(global.rows),					// Array of y positions for each row index
		cols: array_create(global.cols),					// Array of x positions for each col index
		};
	
	var len = array_length(grid.dirs);

	// Find the x and y positions for each row and column index
	for (var i = 0; i < global.cols; i++){
		grid.cols[i] = convert_index_row_col(i, global.grid_origin_x, global.offset_sprite);
	}
	
	for (var i = 0; i < global.rows; i++){
		grid.rows[i] = convert_index_row_col(i, global.grid_origin_y, global.offset_sprite);	
	}
	
	// Check for walls around the grid positions and unblock actions
	var index_offset = 0;
	for (var i = 0; i < global.rows; i++){
		index_offset = i * global.cols;
		for (var j = 0; j <	global.cols; j++){
			grid.dirs[index_offset + j] = grid_eval_walls(grid.cols[j], grid.rows[i], global.offset_sprite/2);
			grid.acts[index_offset + j] = struct.grid_act_eval_func(grid.cols[j], grid.rows[i]);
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
		calling_obj.env.npc[i] = setup_npc_chaser_classic(calling_obj.npc_struct);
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
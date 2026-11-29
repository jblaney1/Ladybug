/*
* Author: Josh Blaney
* Date: 11/28/2026
* 
* Description:
*
*
* Functions:
* - npc_disable_all(game_obj)
* - compute_offset_sections(section, width_total, origin=0)
* - 
*
* Dependencies
*
*/

/**
* Disables all of the npc instances within an object by setting their moveable variable to false.
*
* @arg {obj} game_obj | The object controlling the environment
*/
function npc_disable_all(game_obj){
	for (var i = 0; i < game_obj.npc_count_chasers; i++){
		if (instance_exists(game_obj.env.npc[i])){
			game_obj.env.npc[i].moveable = false;
		}
	}
}


/**
* Iterates through the provided f_scores to construct the most efficient path available from start to goal
*
* @arg    {array} start    | The [row, col] starting position for the path
* @arg    {array} goal     | The [row, col] finish position for the path
* @arg    {array} f_scores | The computed cost of visiting each position
* @return {array}          | The computed best path from start to goal
*/
function npc_eval_best_path(start, goal, f_scores){
	var count = 0;
	var moves = [];
	var len_moves = 0;
	var row = goal[0];
	var col = goal[1];
	var path = array_create(0);
	var rows = array_length(global.maze_grid.rows);
	var cols = array_length(global.maze_grid.cols);
	var max_count = rows * cols;
	var index = row * cols + col;
	var previous = [row, col, index];
	
	while (!(start[0] == row && start[1] == col) && count < max_count){
		count++;
		moves = npc_eval_moves(row, col, index, cols);
		len_moves = array_length(moves);
		array_push(path, [global.maze_grid.cols[col], global.maze_grid.rows[row]]);
		
		for (var i = 0; i < len_moves; i++){
			if (!global.maze_grid.dirs[index][i] && moves[i][2] != previous[2]){
				if (f_scores[moves[i][2]] <= f_scores[index]){
					row = moves[i][0];
					col = moves[i][1];
					index = moves[i][2];
					previous = [row, col, index];
				}
			}
		}
	}
	
	return path;
}


/**
* Computes the a* path between two points [x,y] and [goal_x, goal_y] using the manhattan distance, unless another metric is provided. Automatically calls npc_eval_best_path when a path from the start to goal has been found.
*
* @arg    {real } x      | The starting x position
* @arg    {real } y      | The starting y position
* @arg    {real } goal_x | The destination x position
* @arg    {real } goal_y | The destination y position
* @arg    {func } g      | The travel cost function, defaults to manhattan distance
* @arg    {func } h      | The heuristic function, defaults to manhattan distance
* @return {array} path   | The most efficient path from start to goal
*/
function npc_compute_path_astar(x, y, goal_x, goal_y, g=distance_manhattan, h=distance_manhattan){
	
	var rows = array_length(global.maze_grid.rows);
	var cols = array_length(global.maze_grid.cols);
	var row  = convert_xy_to_row_col(y, global.maze_grid.rows, global.maze_grid.offs);
	var col  = convert_xy_to_row_col(x, global.maze_grid.cols, global.maze_grid.offs);
	var goal = [convert_xy_to_row_col(goal_y, global.maze_grid.rows, global.maze_grid.offs),
				convert_xy_to_row_col(goal_x, global.maze_grid.cols, global.maze_grid.offs)];

	var g_neighbor = 0;
	var len = rows * cols;
	var start = [row, col];	
	var index = row * cols + col;
	var g_scores = array_create(len, infinity);
	var f_scores = array_create(len, infinity);
	var frontier = array_create(1, [row, col, index, h(start, goal)]);
	
	var move = [];
	var moves = [];
	var len_moves = 0;
	
	g_scores[index] = 0;
	f_scores[index] = h(start, goal);
	
	while (array_length(frontier) > 0) {
		row = frontier[0][0];
		col = frontier[0][1];
		index = frontier[0][2];
		
		if (goal[0] == row && goal[1] == col){
			return npc_eval_best_path(start, goal, f_scores);
		}
		
		array_delete(frontier, 0, 1);
		moves = npc_eval_moves(row, col, index, cols);
		len_moves = array_length(moves);
		
		for (var i = 0; i < len_moves; i ++){
			if (!global.maze_grid.dirs[index][i]){
				move = [moves[i][0], moves[i][1]];
				g_neighbor = g_scores[index] + g(move, start);
				if (g_neighbor < g_scores[moves[i][2]]){
					g_scores[moves[i][2]] = g_neighbor;
					f_scores[moves[i][2]] = g_neighbor + h(move, goal);
					if (!array_search_SoA(frontier, moves[i][2])){
						array_push(frontier, [moves[i][0], moves[i][1], moves[i][2], f_scores[moves[i][2]]]);
					}
				}
			}
		}
		
		array_sort(frontier, function(a, b){
			return a[3] - b[3];
		});
	}
	
	return [];
}


/**
* Computes the result of four-way movement [row, col], and index provided an input [row, col], index, and number of cols in a row.
* 
* @arg    {int  } row   | The row to compute movement from
* @arg    {int  } col   | The col to compute movement from
* @arg    {int  } index | The index to compute movement from
* @arg    {int  } cols  | The number of columns in a row
* @return {array}       | The rows, columns, and indices of each movement
*/
function npc_eval_moves(row, col, index, cols){	
	return [[row-1, col  , index - cols],
			[row+1, col  , index + cols],
			[row  , col-1, index - 1   ],
			[row  , col+1, index + 1   ]];
}


/**
* Provides movement operations for npc chasers that mimics the arcade/colecovision movement.
*
* @arg {array} path      | An array of [x,y] values to follow
* @arg {func } path_func | The function to use for path construction
* @arg {real } npc_speed | The total distance to move this step
* @arg {real } step_size | The size of step to take for collision computation
* @arg {int  } count     | The number of small steps to take for collision computation
*/
function npc_move_classic(path, path_func, npc_speed, step_size, count){
	if (array_length(path) > 0){
		
		var len = array_length(path);
		var goal_x = path[len-1][0];
		var goal_y = path[len-1][1];
	
		if (distance_manhattan([x,y],[goal_x,goal_y]) < npc_speed){
			x = goal_x;
			y = goal_y;
			path = path_func();
		}
		else{
			var x_mod = 0;
			var y_mod = 0;
			
			if (goal_y < y){
				y_mod -= step_size;
			}
			else if (goal_y > y){
				y_mod += step_size;
			}
			
			if (goal_x < x){
				x_mod -= step_size;
			}
			else if (goal_x > x){
				x_mod += step_size;
			}
			
			var new_pos = move_collision_check(move_collision_npc, x, y, x_mod, y_mod, count);
			x = (abs(new_pos[0] - x) < npc_speed - step_size) ? x : new_pos[0];
			y = (abs(new_pos[1] - y) < npc_speed - step_size) ? y : new_pos[1];
		}
	
		image_angle = move_eval_spin(xprevious, yprevious, x, y, image_angle);
	}
	else {
		path = path_func();	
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
function npc_path_aggro(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function npc_path_classic(random_num = infinity){	
	if (is_infinity(random_num)){
		random_num = random(100);
	}
	
	if (!self.game_control_obj.arcade){
		if (distance_manhattan([x, y],[obj_player.x, obj_player.y]) > self.aggro_dist){
			random_num = self.follow_path_prob[self.difficulty] + 1;
		}
	}
	
	if (random_num < self.follow_path_prob[self.difficulty]){
		self.path = npc_compute_path_astar(x, y, obj_player.x, obj_player.y);
	}
	else{
		var random_col = random(array_length(global.maze_grid.cols));
		var random_row = random(array_length(global.maze_grid.rows));
		
		self.path = npc_compute_path_astar(x,
		                                   y,
										   global.maze_grid.cols[random_col],
										   global.maze_grid.rows[random_row]);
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
function npc_path_line_of_sight(){
	
	var step_size_x = sprite_get_width(sprite_wall_classic);
	var step_size_y = sprite_get_height(sprite_wall_classic);
	
	self.target_x = obj_player.x;
	self.target_y = obj_player.y;
	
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
function npc_path_omniscient(){
	path_delete(self.path);
	
	self.path = path_add();
	self.target_x = obj_player.x;
	self.target_y = obj_player.y;
	
	self.path_add_point();
	path_start(self.path, self.npc_speed, path_action_reverse, false);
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
function npc_path_scent(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function npc_path_swarm(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function npc_path_wander(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function npc_reset(){
	self.path = array_create(0);
	self.moveable = false;
	x = self.start_x;
	y = self.start_y;
	xprevious = x;
	yprevious = y;
	image_angle = 0;
}
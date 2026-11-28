/*
* Author: Josh Blaney
* Date: 11/24/2026
* 
* Description:
*
*
* Functions:
* - array_sum(input_array)
* - compute_offset_sections(section, width_total, origin=0)
* - 
*
* Dependencies
*
*/

/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function npc_disable_all(game_obj){
	for (var i = 0; i < game_obj.npc_count_chasers; i++){
		if (instance_exists(game_obj.env.npc[i])){
			game_obj.env.npc[i].moveable = false;
		}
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
function npc_eval_best_path(start, goal, f_scores){
	var index = 0;
	var count = 0;
	var moves = [];
	var len_moves = 0;
	var row = goal[0];
	var col = goal[1];
	var previous = [goal, -1];
	var rows = array_length(global.maze_grid.rows);
	var cols = array_length(global.maze_grid.cols);
	var max_count = rows * cols;
	
	
	while (!(start[0] == row && start[1] == col) && count < max_count){
		count++;
		index = row * cols + col;
		moves = npc_eval_moves(row, col, index, cols);
		len_moves = array_length(moves);
		array_push(self.path, [global.maze_grid.cols[col], global.maze_grid.rows[row]]);
		
		for (var i = 0; i < len_moves; i++){
			if (!global.maze_grid.dirs[index][i] && moves[i][1] != previous[1]){
				if (f_scores[moves[i][1]] <= f_scores[index]){
					previous[1] = index;
					row = moves[i][0][0];
					col = moves[i][0][1];
					previous[0] = [row, col];
					break;
				}
			}
		}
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
function npc_compute_path_astar(x, y, goal_x, goal_y, g=distance_manhattan, h=distance_manhattan){
	
	var rows = array_length(global.maze_grid.rows);
	var cols = array_length(global.maze_grid.cols);
	var row  = convert_xy_to_row_col(y, global.maze_grid.rows, global.maze_grid.offs);
	var col  = convert_xy_to_row_col(x, global.maze_grid.cols, global.maze_grid.offs);
	var goal = [convert_xy_to_row_col(goal_y, global.maze_grid.rows, global.maze_grid.offs),
				convert_xy_to_row_col(goal_x, global.maze_grid.cols, global.maze_grid.offs)];

	var len = rows * cols;
	var g_neighbor = 0;
	var start = [row, col];	
	var index = row * cols + col;
	var g_scores = array_create(len, infinity);
	var f_scores = array_create(len, infinity);
	var frontier = array_create(1, [start, h(start, goal)]);
	
	var moves = [];
	var len_moves = 0;
	
	g_scores[index] = 0;
	f_scores[index] = h(start, goal);
	
	while (array_length(frontier) > 0) {		
		row = frontier[0][0][0];
		col = frontier[0][0][1];
		
		if (goal[0] == row && goal[1] == col){
			npc_eval_best_path(start, goal, f_scores);
			break;
		}
		
		index = row * cols + col;
		array_delete(frontier, 0, 1);
		moves = npc_eval_moves(row, col, index, cols);
		len_moves = array_length(moves);
		
		for (var i = 0; i < len_moves; i ++){
			if (!global.maze_grid.dirs[index][i]){
				g_neighbor = g_scores[index] + g(moves[i][0], start);
				if (g_neighbor < g_scores[moves[i][1]]){
					g_scores[moves[i][1]] = g_neighbor;
					f_scores[moves[i][1]] = g_neighbor + h(moves[i][0], goal);
					if (!array_contains(frontier, index)){
						array_push(frontier, [moves[i][0], f_scores[moves[i][1]]]);
					}
				}
			}
		}
		
		array_sort(frontier, function(a, b)
			{
				return a[1] - b[1];	
			}
		);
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
function npc_eval_moves(row, col, index, cols){	
	return [[[row-1, col  ], index - cols],
			[[row+1, col  ], index + cols],
			[[row  , col-1], index - 1   ],
			[[row  , col+1], index + 1   ]];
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
function npc_move_classic(){
	if (array_length(self.path) > 0){
		
		var len = array_length(self.path);
		var goal_x = self.path[len-1][0];
		var goal_y = self.path[len-1][1];
	
		if (distance_manhattan([x,y],[goal_x,goal_y]) < self.npc_speed){
			x = goal_x;
			y = goal_y;
			self.func_path();
		}
		else{
			var x_mod = 0;
			var y_mod = 0;
			
			if (goal_y < y){
				y_mod = -self.step_size;
			}
			else if (goal_y > y){
				y_mod = self.step_size;
			}
			
			if (goal_x < x){
				x_mod = -self.step_size;
			}
			else if (goal_x > x){
				x_mod = self.step_size;
			}
			
			var new_pos = move_collision_check(x, y, x_mod, y_mod, self.collision_check_count);
			x = new_pos[0];
			y = new_pos[1];
		}
	
		image_angle = move_eval_spin(xprevious, yprevious, x, y, image_angle);
	}
	else {
		self.func_path();	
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
	self.path = array_create(0);
	if (is_infinity(random_num)){
		random_num = random(100);
	}
	
	if (!self.game_control_obj.arcade){
		if (distance_manhattan([x, y],[obj_player.x, obj_player.y]) > self.aggro_dist){
			random_num = self.follow_path_prob[self.difficulty] + 1;
		}
	}
	
	if (random_num < self.follow_path_prob[self.difficulty]){
		npc_compute_path_astar(x, y, obj_player.x, obj_player.y);
	}
	else{
		var random_col = random(array_length(global.maze_grid.cols));
		var random_row = random(array_length(global.maze_grid.rows));
		npc_compute_path_astar(x,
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
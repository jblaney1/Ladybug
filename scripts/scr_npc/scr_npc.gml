/*
* Author: Josh Blaney
* Year: 2026
* 
* Description:
* NPC specific functions for pathing and collisions.
*
* Functions:
* - npc_disable_all(game_obj)
* - npc_eval_best_path(start, goal, f_scores)
* - npc_compute_line_of_sight()
* - npc_compute_path_astar(x, y, goal_x, goal_y, g=distance_manhattan, h=distance_manhattan)
* - npc_eval_moves(row, col, index, cols)
* - npc_move_classic(path, path_func, npc_speed, step_size, count)
* - npc_path_dist(aggro_dist, follow_prob=100, random_num=0)
* - npc_path_classic(random_num = infinity)
* - npc_path_line_of_sight()
* - npc_path_omniscient()
* - npc_path_random()
* - npc_path_scent()
* - npc_path_swarm()
* - npc_reset()
* - npc_unstick()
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
* Disables all of the npc instances within an object by setting their moveable variable to false and then waiting the specified amount of time to set their moveable to true again.
*
* @arg {obj } game_obj   | The object controlling the environment
* @arg {real} move_delay | The amount of time (in seconds) to delay npc movement
*/
function npc_disable_all_temporary(game_obj, move_delay){
	for (var i = 0; i < game_obj.npc_count_chasers; i++){
		if (instance_exists(game_obj.env.npc[i])){
			game_obj.env.npc[i].moveable = false;
			game_obj.env.npc[i].alarm[1] = game_get_speed(gamespeed_fps) * move_delay;
		}
	}
}


/**
* Iterates through the provided grid traversal efficiency array (f_scores) starting from the goal position (goal) and building a path backward to the npc's current position (start).
*
* @arg    {array} start    | The [row, col] starting position for the path
* @arg    {array} goal     | The [row, col] finish position for the path
* @arg    {array} f_scores | The computed cost of visiting each position
* @return {array}          | The computed best path from start to goal
*/
function npc_eval_best_path(start, goal, f_scores){
	var count = 0;									// The number of points on the path
	var moves = [];									// The available moves from the current pos
	var len_moves = 0;								// The number of available moves from the current pos
	var path = array_create(0);						// The constructed path
	var rows = array_length(global.maze_grid.rows);	// The number of rows in the grid
	var cols = array_length(global.maze_grid.cols);	// The number of cols in the grid
	
	var row = goal[0];								// The current row index
	var col = goal[1];								// The current col index
	var max_count = rows * cols;					// The max path length to consider
	var index = row * cols + col;					// The current grid pos index
	var previous = [row, col, -1];					// The previously checked grid pos
	
	while (!(start[0] == row && start[1] == col) && count < max_count){
		count++;
		moves = npc_eval_moves(row, col, index, cols);
		len_moves = array_length(moves);
		array_push(path, [global.maze_grid.cols[col], global.maze_grid.rows[row]]);
		
		for (var i = 0; i < len_moves; i++){
			if (moves[i][2] != previous[2] && f_scores[moves[i][2]] < f_scores[index]){
				previous = [row, col, index];
				row = moves[i][0];
				col = moves[i][1];
				index = moves[i][2];
			}
		}
	}
	
	return array_reverse(path);
}


/**
* Projects a line from the caller to the player, checking periodically for walls. Returns true if the LOS is unimpeded and false if a wall is found;
*
*/
function npc_compute_line_of_sight(){
	
	var new_x = x;
	var new_y = y;
	var steps = 0;
	var step_x = 0;
	var step_y = 0;
	var npc_row = convert_xy_to_row_col(y           , global.maze_grid.rows, global.maze_grid.offs);
	var npc_col = convert_xy_to_row_col(x           , global.maze_grid.cols, global.maze_grid.offs);
	var ply_row = convert_xy_to_row_col(obj_player.y, global.maze_grid.rows, global.maze_grid.offs);
	var ply_col = convert_xy_to_row_col(obj_player.x, global.maze_grid.cols, global.maze_grid.offs);
	
	if (npc_row == ply_row){
		steps = abs(obj_player.x - x) / obj_wall.sprite_height;
		step_x = (obj_player.x > x) ? obj_wall.sprite_height : -obj_wall.sprite_height;
	}
	else if (npc_col == ply_col){
		steps = abs(obj_player.y - y) / obj_wall.sprite_height;
		step_y = (obj_player.y > y) ? obj_wall.sprite_height : -obj_wall.sprite_height;
	}
	
	for (var i = 0; i < steps; i++){
		new_x += step_x;
		new_y += step_y;
		if (place_meeting(new_x, new_y, obj_wall)){
			return false;
		}
	}
	
	return true;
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
	
	var rows = array_length(global.maze_grid.rows); // The number of rows in the grid
	var cols = array_length(global.maze_grid.cols); // The number of cols in the grid
	
	// This instances current row pos
	var row  = convert_xy_to_row_col(y, 
	                                 global.maze_grid.rows, 
									 global.maze_grid.offs);
	
	// This instances current col pos
	var col  = convert_xy_to_row_col(x, 
	                                 global.maze_grid.cols, 
									 global.maze_grid.offs);
	
	// The goal [row, col] to find a path to
	var goal = [convert_xy_to_row_col(goal_y, 
	                                  global.maze_grid.rows, 
									  global.maze_grid.offs),
				convert_xy_to_row_col(goal_x, 
				                      global.maze_grid.cols, 
									  global.maze_grid.offs)];

	var g_neighbor = 0;													// The estimated distance from start (g_score) of a neighboring grid pos
	var len = rows * cols;												// The number of pos in the grid
	var start = [row, col];												// The starting [row, col] pos
	var index = row * cols + col;										// The current index in the grid
	var g_scores = array_create(len, infinity);							// The computed distance from start
	var f_scores = array_create(len, infinity);							// The computed distance to goal
	var frontier = array_create(1, [row, col, index, h(start, goal)]);	// The list of next pos to investigate
	
	var moves = [];														// The moves available at the current pos
	var movement = [];													// The movement to be investigated from the current pos
	var len_moves = 0;													// The number of moves available at the current pos
	
	g_scores[index] = 0;
	f_scores[index] = h(start, goal);
	
	while (array_length(frontier) > 0) {
		// Get the next pos to investigate
		row = frontier[0][0];
		col = frontier[0][1];
		index = frontier[0][2];
		
		// If we have found the goal construct the path and return it
		if (goal[0] == row && goal[1] == col){
			return npc_eval_best_path(start, goal, f_scores);
		}
		
		// Clear the current pos from the frontier
		array_delete(frontier, 0, 1);
		
		// Get the moves available from this pos
		moves = npc_eval_moves(row, col, index, cols);
		len_moves = array_length(moves);
		
		// Investigate each move to see if one is better than our current pos
		for (var i = 0; i < len_moves; i ++){
			movement = [moves[i][0], moves[i][1]];
			g_neighbor = g_scores[index] + g(movement, start);
			if (g_neighbor <= g_scores[moves[i][2]]){
				g_scores[moves[i][2]] = g_neighbor;
				f_scores[moves[i][2]] = g_neighbor + h(movement, goal);
				if (!array_search_SoA(frontier, moves[i][2])){
					array_push(frontier, [moves[i][0], moves[i][1], moves[i][2], f_scores[moves[i][2]]]);
				}
			}
		}
		
		// Sort the frontier to investigate estimated efficient paths first
		array_sort(frontier, function(a, b){
			return a[3] - b[3];
		});
	}
	
	return [];
}


/**
* Computes the result of four-way movement [row, col], and index provided an input [row, col], index, and number of cols in a row. The returned array is formatted as [up, down, left, right] with each direction holding [row, col, index].
* 
* @arg    {int  } row   | The row to compute movement from
* @arg    {int  } col   | The col to compute movement from
* @arg    {int  } index | The index to compute movement from
* @arg    {int  } cols  | The number of columns in a row
* @return {array}       | The rows, columns, and indices of each movement
*/
function npc_eval_moves(row, col, index, cols){	
	var moves = [];
	
	if (!global.maze_grid.dirs[index][0]){
		array_push(moves, [row-1, col  , index - cols]);
	}
	
	if (!global.maze_grid.dirs[index][1]){
		array_push(moves, [row+1, col  , index + cols]);
	}
	
	if (!global.maze_grid.dirs[index][2]){
		array_push(moves, [row  , col-1, index - 1   ]);
	}
	
	if (!global.maze_grid.dirs[index][3]){
		array_push(moves, [row  , col+1, index + 1   ]);
	}
	
	return moves;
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
		var goal_x = path[0][0];
		var goal_y = path[0][1];
	
		if (distance_manhattan([x,y],[goal_x,goal_y]) < npc_speed){
			x = goal_x;
			y = goal_y;
			path = path_func();
		}
		else{
			var step_x = 0;
			var step_y = 0;
			
			if (goal_y < y){
				step_y -= step_size;
			}
			else if (goal_y > y){
				step_y += step_size;
			}
			
			if (goal_x < x){
				step_x -= step_size;
			}
			else if (goal_x > x){
				step_x += step_size;
			}
			
			move(step_x, step_y, npc_speed, count, move_collision_npc);
		}
	}
	else {
		path = path_func();	
	}
}


/**
* A distance based aggro pathing function. Random walk unless the player is within the aggro distance. Then, check the prob that the npc should follow the exact path to the player and only aggro if the random number is less than the follow prob.
* 
* @arg {real} aggro_dist  | The distance to activate exact pathing from 
* @arg {real} follow_prob | The probability of following the exact path
* @arg {real} random_num  | A random number to decide when to exact path
*/
function npc_path_dist(aggro_dist, follow_prob=100, random_num=0){
	if (distance_manhattan([x,y], [obj_player.x, obj_player.y]) < aggro_dist && random_num < follow_prob){
		npc_path_omniscient();
	}
	else{
		npc_path_random();
	}
}


/**
* The classic npc pathing for Ladybug. For the arcade version, a random variable switched between random paths and exact paths on every step. For the Colecovision version, an agro distance was set and only when the chasers were within that distance would the arcade pathing apply, otherwise the pathing is random.
*
* @arg {real} random_num | The random chance that the npc follows the exact path to the player
*/
function npc_path_classic(random_num = infinity){	
	if (is_infinity(random_num)){
		random_num = random(100);
	}
		
	if (!self.game_control_obj.arcade){
		npc_path_dist(self.aggro_dist, self.follow_path_prob[self.difficulty], random_num);
	}
	else{
		if (random_num <= self.follow_path_prob[self.difficulty]){
			npc_path_omniscient();
		}
		else{
			npc_path_random();
		}	
	}
}


/**
* Line of sight based pathing. First determine if there is a direct line of sight to the player, then compute the exact path if there is LOS; otherwise, compute a random path.
* 
*/
function npc_path_line_of_sight(){
	if (npc_compute_line_of_sight()){
		npc_path_omniscient();
	}
	else{
		npc_path_random();	
	}
}


/**
* Computes the exact best path to the player from any position to any position with no limiting factors.
* 
*/
function npc_path_omniscient(){
	self.path = npc_compute_path_astar(x, y, obj_player.x, obj_player.y);
}

/**
* Computes the exact best path to a random pos in the grid with no limiting factors.
*
*/
function npc_path_random(){
	var random_col = random(array_length(global.maze_grid.cols));
	var random_row = random(array_length(global.maze_grid.rows));
		
	self.path = npc_compute_path_astar(x,
		                               y,
									   global.maze_grid.cols[random_col],
									   global.maze_grid.rows[random_row]);	
}


/**
* If the npc stumbles across the path that the player has taken recently (recent_step_count), the npc follows the players path with a random prob (prob_of_losing_scent) of losing the players scent. Otherwise the npc paths randomly.
* 
*/
function npc_path_scent(){}


/**
* 
* 
*/
function npc_path_swarm(){}


/**
* Moves the npc back to its starting position and sets its movement flag to false.
*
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


/**
* Unsticks an npc by forcibly moving it to the closest grid center point, taking one step toward an opening, and then computing a new random path.
*
*/
function npc_unstick(){
	var col = convert_xy_to_row_col(x, global.maze_grid.cols, global.maze_grid.offs);
	var row = convert_xy_to_row_col(y, global.maze_grid.rows, global.maze_grid.offs);
	var cols = array_length(global.maze_grid.cols);
	var index = row * cols + col;
	
	x = global.maze_grid.cols[col];
	y = global.maze_grid.rows[row];
	
	var moves = npc_eval_moves(row, col, index, cols);
	
	if (array_length(moves) > 0){
		if (moves[0][1] < y){
			y -= self.npc_speed;
		}
		else if (moves[0][1] > y) {
			y += self.npc_speed;	
		}
		
		if (moves[0][0] < x){
			x -= self.npc_speed;	
		}
		else if (moves[0][0] > x){
			x += self.npc_speed;	
		}
	}
	
	self.path_func(100);
}
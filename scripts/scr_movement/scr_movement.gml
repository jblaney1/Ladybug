/*
* Author: Josh Blaney
* Year: 2026
* 
* Description:
* Functions to control movement for any instance including both the 
* players and the npc.
*
* Functions:
* - move(step_x, step_y, move_speed, num_checks)
* - move_collision_check(check_func, x_pos, y_pos, x_mod=0, y_mod=0, count=1, obj=obj_wall)
* - move_collision_npc(x_pos, y_pos, obj)
* - move_collision_player(x_pos, y_pos, obj)
* - move_eval_rail(origin, rail_offset, pos, curve)
* - move_eval_spin(last_x, last_y, obj_x, obj_y, last_angle)
* - move_eight_way(move_speed, num_checks)
* - move_four_way(move_speed, num_checks)
* - move_gate_classic()
*
* Dependencies
*
*/


/**
* Performs a rail check to ensure the player is moving along an axis in the grid and then moves the player and aligns their sprite in the direction of movement.
*
* @arg {real} step_x     | The size of steps to take when checking for collisions in x
* @arg {real} step_y     | The size of steps to take when checking for collisions in y
* @arg {real} move_speed | The total movement speed that will occur during movement
* @arg {int } num_checks | The number of collisions checks to make during movement
*/
function move(step_x, step_y, move_speed, num_checks, collision_func){
	
	if (step_y != 0){
		var eval_rail_x = move_eval_rail(global.grid_origin_x,
										 global.offset_sprite,
										 x,
										 self.rail_curve);
									
		x = (eval_rail_x.on_rail) ? x : eval_rail_x.pos;
	}
	
	if (step_x != 0){
		var eval_rail_y = move_eval_rail(global.grid_origin_y,
										 global.offset_sprite,
										 y,
										 self.rail_curve);
									
		y = (eval_rail_y.on_rail) ? y : eval_rail_y.pos;
	}
	
	var movement = move_collision_check(collision_func, x, y, step_x, step_y, num_checks);
	
	x = (abs(movement[0] - x) < move_speed) ? x : movement[0];
	y = (abs(movement[1] - y) < move_speed) ? y : movement[1];
	
	image_angle = move_eval_spin(xprevious, yprevious, x, y, image_angle);	
}


/**
* Projects movement (x_mod, y_mod) a specified number of steps (steps) from a starting point (x_pos, y_pos), checking for collisions as defined by a provided function (check_func), and returns a new position as close to the full movement as possible without encountering a collision.
*
* @arg    {func} check_func | The collision function to evaluate
* @arg    {real} x_pos      | The starting x pos
* @arg    {real} y_pos      | The starting y pos
* @arg    {real} x_mod      | The step size in the x dimension
* @arg    {real} y_mod      | The step size in the y dimension
* @arg    {int } steps      | The number of steps to take
* @arg    {obj } obj        | The object to check collisions against
* @return {array}           | The new position is [x, y] format
*/
function move_collision_check(check_func, x_pos, y_pos, x_mod=0, y_mod=0, steps=1, obj=obj_wall){
	var new_x = x_pos;
	var new_y = y_pos;
	
	for (var i = 0; i < steps; i++){
		if (check_func(new_x + x_mod, new_y + y_mod, obj)){
			new_x += x_mod;
			new_y += y_mod;
		}
	}
	
	return [new_x, new_y];
}


/**
* The npc collision function only checks for a wall object but does not look for gate collisions. If there is a wall object the function returns false, if there is no wall object the function returns true
*
* @arg    {real} x_pos | The x position to check
* @arg    {real} y_pos | The y position to check
* @arg    {obj } obj   | The object to check for
* @return {bool}       | Will a collision occur?
*/
function move_collision_npc(x_pos, y_pos, obj){
	return !place_meeting(x_pos, y_pos, obj);
}


/**
* The player collision function checks for both a wall obj and gate logic. If there is a wall collision the return is false, if there is a gate collision or no collision the return is true.
*
* @arg    {real} x_pos | The x position to check
* @arg    {real} y_pos | The y position to check
* @arg    {obj } obj   | The object to check for
* @return {bool}       | Will a collision occur?
*/
function move_collision_player(x_pos, y_pos, obj){
	return !place_meeting(x_pos, y_pos, obj) || player_eval_gate_check(x_pos, y_pos); 	
}


/**
* Checks if the position is on a grid defined rail with a snapping offset defined by curve. Returns the adjusted rail position and a flag to show if the position was adjusted.
*
* @arg    {real  } origin      | The origin of the dimensions to check
* @arg    {real  } rail_offset | The offset between rails
* @arg    {real  } pos         | The position to check against the rail
* @arg    {real  } curve       | The snap adjustment to make in evaluation
* @return {struct}             | The adjustment flag and new position
*/
function move_eval_rail(origin, rail_offset, pos, curve){
	
	var new_pos = pos;
	var new_rail = true;
	var current_rail = (pos - origin) / rail_offset;
	
	if (frac(current_rail) > 1 - curve){
		new_rail = false;
		new_pos = origin + (ceil(current_rail) * rail_offset);
	}
	else if (frac(current_rail) < curve) {
		new_rail = false;
		new_pos = origin + (floor(current_rail) * rail_offset);	
	}
	
	return {
		on_rail:	new_rail,
		pos:		new_pos
	};
}


/**
* Checks for changes in x and y position and provides the  new angle to set the image_angle to in order to keep the sprite facing in the direction of movememnt.
* 
* @arg    {real} last_x     | The previous x pos of the obj
* @arg    {real} last_y     | The previous y pos of the obj
* @arg    {real} obj_x      | The current x pos of the obj
* @arg    {real} obj_y      | The current y pos of the obj
* @arg    {int } last_angle | The previous orientation of the obj
* @return {int }            | The new orientation of the obj
*/
function move_eval_spin(last_x, last_y, obj_x, obj_y, last_angle){
	var angle = last_angle;
	
	if (last_y > obj_y) {
		angle = 0;
	}
	else if (last_y < obj_y){
		angle = 180;
	}
	else if (last_x < obj_x){
		angle = 270;
	}
	else if (last_x > obj_x){
		angle = 90;
	}
	
	return angle;
}


/**
* Checks for player input and moves the player instance accordingly. This function allows diagonal movement.
*
* @arg {real} move_speed | The number of pixels to move
* @arg {int } num_checks | The number of steps to break the movement into
*/
function move_eight_way(move_speed, num_checks){
	var step_y = 0;
	var step_x = 0;
	
	if (InputCheck(INPUT_VERB.UP)){
		step_y -= move_speed / num_checks;
	}
	
	if (InputCheck(INPUT_VERB.DOWN)){
		step_y += move_speed / num_checks
	}

	if (InputCheck(INPUT_VERB.LEFT)){
		step_x -= move_speed / num_checks;
	}
	
	if (InputCheck(INPUT_VERB.RIGHT)){
		step_x += move_speed / num_checks;
	}
	
	move(step_x, step_y, move_speed, num_checks, move_collision_player);
}


/**
* Checks for player input and moves the player instance accordingly. This function does not allow diagonal movement.
*
* @arg {real} move_speed | The number of pixels to move
* @arg {int } num_checks | The number of steps to break the movement into
*/
function move_four_way(move_speed, num_checks){
	var step_x = 0;
	var step_y = 0;
	
	if (InputCheck(INPUT_VERB.UP)){
		step_y -= (move_speed / num_checks);
	}
	
	else if (InputCheck(INPUT_VERB.DOWN)){
		step_y += (move_speed / num_checks);
	}

	else if (InputCheck(INPUT_VERB.LEFT)){
		step_x -= (move_speed / num_checks);
	}
	
	else if (InputCheck(INPUT_VERB.RIGHT)){
		step_x += (move_speed / num_checks);
	}
	
	move(step_x, step_y, move_speed, num_checks, move_collision_player);
}


/**
* Changes the image angle of the gate thus spinning it about its axis. Then it calls the grid update function to keep the global grid object current.
*/
function move_gate_classic(){
	self.image_angle += 90;
	grid_update_dirs_gate(global.maze_grid, self.x, self.y);
}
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
function move_collision_check(x_pos, y_pos, x_mod=0, y_mod=0, count=1, obj=obj_wall){
	var new_x = x_pos;
	var new_y = y_pos;
	
	for (var i = 0; i < count; i++){
		if (!place_meeting(new_x + x_mod, new_y + y_mod, obj)){
			new_x += x_mod;
			new_y += y_mod;
		}
	}
	
	return [new_x, new_y];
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
		position:	new_pos
	};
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


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function move_eight_way(){
	var new_x = x;
	var new_y = y;
	
	if (InputCheck(INPUT_VERB.UP)){
		new_y -= self.player_speed;
	}
	
	if (InputCheck(INPUT_VERB.DOWN)){
		new_y += self.player_speed;
	}

	if (InputCheck(INPUT_VERB.RIGHT)){
		new_x += self.player_speed;
	}

	if (InputCheck(INPUT_VERB.LEFT)){
		new_x -= self.player_speed;
	}
	
	if (!place_meeting(x, new_y, obj_wall) || player_eval_gate_check(x, new_y)){
		y = new_y;
	}
	
	if (!place_meeting(new_x, y, obj_wall) || player_eval_gate_check(new_x, y)){
		x = new_x;
	}
	
	image_angle = move_eval_spin(xprevious, yprevious, x, y, image_angle);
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
function move_four_way(){
	var new_x = x;
	var new_y = y;
	
	if (InputCheck(INPUT_VERB.UP)){
		new_y -= self.player_speed;
	}
	
	else if (InputCheck(INPUT_VERB.DOWN)){
		new_y += self.player_speed;
	}

	else if (InputCheck(INPUT_VERB.RIGHT)){
		new_x += self.player_speed;
	}

	else if (InputCheck(INPUT_VERB.LEFT)){
		new_x -= self.player_speed;
	}
	
	if (new_y != y){
		var eval_rail_x = move_eval_rail(self.origin_x,
										self.offset_sprite,
										x,
										self.rail_curve);
									
		x = (eval_rail_x.on_rail) ? x : eval_rail_x.position;
		
		if (!place_meeting(x, new_y, obj_wall) || player_eval_gate_check(x, new_y)){
			y = new_y;
		}
	}
	else if (new_x != x){
		var eval_rail_y = move_eval_rail(self.origin_y,
										self.offset_sprite,
										y,
										self.rail_curve);
									
		y = (eval_rail_y.on_rail) ? y : eval_rail_y.position;
		
		if (!place_meeting(new_x, y, obj_wall) || player_eval_gate_check(new_x, y)){
			x = new_x;
		}
	}
	
	image_angle = move_eval_spin(xprevious, yprevious, x, y, image_angle);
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
function move_gate_classic(){
	self.image_angle += 90;
	grid_update_dirs(global.maze_grid, self.x, self.y);
}
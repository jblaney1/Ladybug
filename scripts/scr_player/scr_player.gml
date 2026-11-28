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
function player_destroy(struct){
	var keys = variable_struct_get_names(struct);
	var len1 = array_length(keys);
	for (var i = 0; i < len1; i++){
		var values = struct[$ keys[i]];
		if (typeof(values) == "array"){
			var len2 = array_length(values);
			for (var j = 0; j < len2; j++){
				instance_destroy(values[j]);
			}
		}
		else{
			instance_destroy(values);
		}
	}
	
	delete self.players[self.player_index];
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
function player_eval_level_up_classic(){
	if (self.count_items < 110){
		self.game_control_obj.alarm[1] = game_get_speed(gamespeed_fps) * 2;	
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
function player_eval_game_over_classic(player){
	return player.player_lives < 0;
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
function player_eval_gate_check(check_x, check_y){
	var check = false;
	var wall_instance = instance_place(check_x, check_y, obj_wall);
	
	if (wall_instance != noone){
		var dist_to_player = distance_to_point(wall_instance.x, wall_instance.y) 
		var player_head_overlap = dist_to_player > sprite_get_height(self.sprite_index) / 8;
		var player_gate_overlap = dist_to_player < sprite_get_height(sprite_gate_flap) / 8;
		
		if (player_head_overlap && player_gate_overlap){
			wall_instance.alarm[0] = wall_instance.moveable;
			check = (wall_instance != noone) ? wall_instance.moveable : false;
		}
	}
	
	return check;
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
function player_interact_item_classic(){

	if (other.sprite_index == sprite_skull){
		self.game_control_obj.alarm[0] = 1;
	}
	else{
		if (array_contains(game_control_obj.veggie_sprites, other.sprite_index)){
			self.func_veg_interact();
		}
		else if (other.sprite_index == sprite_aphid){
			self.count_items -= 1;
			self.player_score += 10 * self.player_multipliers[self.player_multiplier_index];
		}
		else{
			self.count_items -= 1;
			self.player_score += 100 * self.player_multipliers[self.player_multiplier_index] * self.game_control_obj.score_multiplier;
			if (self.game_control_obj.score_multiplier_index == 0){
				player_interact_item_heart();
			}
			else if (self.game_control_obj.score_multiplier_index == 1){
				player_interact_item_extra();
			}
			else if (self.game_control_obj.score_multiplier_index == 2){
				player_interact_item_harvest();
			}
		}
		self.func_objective(self.count_items);
	}
	instance_destroy(other);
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
function player_interact_item_extra(){
	var instance_index;
	
	switch(other.sprite_index){
		case sprite_item_A:
			instance_index = 4;
			break;
		case sprite_item_E:
			instance_index = 0;
			break;
		case sprite_item_R:
			instance_index = 3;
			break;
		case sprite_item_T:
			instance_index = 2;
			break;
		case sprite_item_X:
			instance_index = 1;
			break;
		default:
			instance_index = -1;
			break;
	}
		
	if (instance_index >= 0){
		self.player_extra[instance_index] = 1;
		maze_set_banner_instance_alpha(self.env.banner, "extra", instance_index, 1);
		if (array_sum(self.player_extra) == 5){
			self.moveable = false;
			self.player_lives += 1;
			self.player_extra = array_create(5, 0);
			npc_disable_all(self.game_control_obj);
			self.game_control_obj.alarm[1] = game_get_speed(gamespeed_fps) * 2;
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
function player_interact_item_harvest(){
	var instance_index;
	
	switch(other.sprite_index){
		case sprite_item_A:
			instance_index = 1;
			break;
		case sprite_item_E:
			instance_index = 4;
			break;
		case sprite_item_H:
			instance_index = 0;
			break;
		case sprite_item_R:
			instance_index = 2;
			break;
		case sprite_item_S:
			instance_index = 5;
			break;
		case sprite_item_T:
			instance_index = 6;
			break;
		case sprite_item_V:
			instance_index = 3;
			break;
		default:
			instance_index = -1;
			break;
	}
		
	if (instance_index >= 0){
		self.player_harvest[instance_index] = 1;
		maze_set_banner_instance_alpha(self.env.banner, "harvest", instance_index, 1);
		if (array_sum(self.player_harvest) == 7){
			self.harvest = true;
			self.moveable = false;
			npc_disable_all(self.game_control_obj);
			self.player_harvest = array_create(7, 0);
			
			self.game_control_obj.alarm[1] = game_get_speed(gamespeed_fps) * 2;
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
function player_interact_item_heart(){	
	if (other.sprite_index == sprite_item_heart){
		maze_set_banner_instance_alpha(self.env.banner, "multiplier", 2 * self.player_multiplier_index, 1);
		self.player_multiplier_index += 1;	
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
function player_interact_item_veggie_classic(){
	self.player_score += self.game_control_obj.veggie_value_base * self.game_control_obj.player_level * self.player_multipliers[self.player_multiplier_index];	
	instance_destroy(other);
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
function player_interact_npc_classic(){
	self.moveable = false;
	other.moveable = false;
	self.player_lives -= 1;
	self.sprite_index = sprite_death;
	self.game_control_obj.alarm[0] = game_get_speed(gamespeed_fps) * 2;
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
function player_level_up_classic(player, pc_struct, item_struct, maze_struct){
	player_reset_classic(player.player, pc_struct);
	player_reset_trackers(player.player, pc_struct);
	player_reset_gates(player);
	player_reset_aphids(player);
	player_reset_items(player);
	
	var items = setup_items_classic(item_struct);
	
	player.aphids = items.aphids;
	player.items = items.items;
	
	player.gates = setup_walls_gate_flaps(maze_struct);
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
function player_reset_aphids(player){
	for (var i = 0; i < array_length(player.aphids); i++){
		instance_destroy(player.aphids[i]);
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
function player_reset_gates(player){
	for (var i = 0; i < array_length(player.gates); i++){
		instance_destroy(player.gates[i]);	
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
function player_reset_items(player){
	for (var i = 0; i < array_length(player.items); i++){
		instance_destroy(player.items[i]);	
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
function player_reset_classic(pc_object, pc_struct){
	pc_object.x = pc_object.start_x;
	pc_object.y = pc_object.start_y;
	
	pc_object.xprevious = pc_object.start_x;
	pc_object.yprevious = pc_object.start_y;
	
	pc_object.moveable     = true;
	pc_object.image_angle  = 0;
	pc_object.sprite_index = pc_struct.player_sprite;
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
function player_reset_trackers(pc_object, pc_struct){
	pc_object.player_multiplier_index = 0;
	pc_object.count_items = get_item_count(pc_struct);
}
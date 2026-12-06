/*
* Author: Josh Blaney
* Year: 2026
* 
* Description:
* Player control and interaction functions, defines how the player interacts with 
* the environment and when to trigger events such as level up and death.
*
* Functions:
* - player_death_classic()
* - player_destroy(struct)
* - player_eval_level_up_classic()
* - player_eval_game_over_classic(player)
* - player_eval_gate_check(pos_x, pos_y)
* - player_interact_item_classic()
* - player_interact_item_extra()
* - player_interact_item_harvest()
* - player_interact_item_heart()
* - player_interact_item_veggie_classic()
* - player_level_up()
* - player_level_up_classic_helper(player, pc_struct, item_struct, maze_struct)
* - player_reset_classic(pc_object, pc_struct)
* - player_reset_trackers_classic(pc_object, pc_struct)
*
* Dependencies
*
*/


/**
* Define the events that occur when the player dies from any cause. Freeze the player and the npc, reduce the number of player lives, change the player sprite to the death sprite, and notify the game control object on alarm 0.
*
*/
function player_death_classic(){
	self.moveable = false;
	self.player_lives -= 1;
	self.sprite_index = sprite_death;
	npc_disable_all(self.game_control_obj);
	self.game_control_obj.alarm[0] = game_get_speed(gamespeed_fps) * 2;
}


/**
* Iterates through a struct and destroys all of the assets associated with that structure, including the structure itself.
* 
* @arg {struct} struct | The structure to iterate through and destroy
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
	
	delete struct;
}


/**
* Evaluates if a level up event should be triggered. Level up events are processed by the game control object alarm 1.
*
*/
function player_eval_level_up_classic(){
	if (self.count_items < 1){
		player_level_up();
	}
}


/**
* Evaluates if a game over event should be triggered.
* 
* @arg    {obj } player | A player object to check against 
* @return {bool}        | Does the player still have lives?
*/
function player_eval_game_over_classic(player){
	return player.player_lives < 0;
}


/**
* Checks for a collision with a gate (moveable wall object) at the provided position.
*
* @arg    {real} pos_x | The x pos to evaluate a collision at
* @arg    {real} pos_y | The y pos to evaluate a collision at
* @return {bool} check | The result of the collision check
*/
function player_eval_gate_check(pos_x, pos_y){
	var check = false;
	var wall_instance = instance_place(pos_x, pos_y, obj_wall);
	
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


/**
* Determines what happens when the player interacts with an item in the classic ladybug scheme.
* 
*/
function player_interact_item_classic(){

	// Collision with a skull item, kill player
	if (other.sprite_index == sprite_skull){
		player_death_classic();
	}
	else{
		// Collision with a veggie, increase score and freeze npc
		if (array_contains(game_control_obj.veggie_sprites, other.sprite_index)){
			self.veg_interact_func();
		}
		// Collision with an aphid, increase score
		else if (other.sprite_index == sprite_aphid){
			self.count_items -= 1;
			self.player_score += 10 * self.player_multipliers[self.player_multiplier_index];
		}
		else{
			// Collision with a letter or heart item, increase score and check banner flags against multiplier flags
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
		self.objective_func(self.count_items);
	}
	
	// Always destroy the item when a collision occurs
	instance_destroy(other);
}


/**
* Defines what happens when the player interacts with a letter from EXTRA while the letters are in the correct state to collect a EXTRA letter.
* 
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
			self.player_lives += 1;
			self.player_extra = array_create(5, 0);
			player_level_up();
		}
	}	
}


/**
* Defines what happens when the player interacts with a letter from HARVEST while the letters are in the correct state to collect a HARVEST letter.
* 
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
			self.player_harvest = array_create(7, 0);
			player_level_up();
		}
	}	
}


/**
* Defines what happens when the player interacts with a heart while the items are in the correct state to collect a heart.
* 
*/
function player_interact_item_heart(){	
	if (other.sprite_index == sprite_item_heart){
		maze_set_banner_instance_alpha(self.env.banner, "multiplier", 2 * self.player_multiplier_index, 1);
		self.player_multiplier_index += 1;
	}	
}


/**
* Defines what happens when the player interacts with a veggie object in the classic game scheme.
* 
*/
function player_interact_item_veggie_classic(){
	instance_destroy(other);
	npc_disable_all_temporary(self.game_control_obj, self.game_control_obj.npc_veggie_delay);
	self.player_score += self.game_control_obj.veggie_value_base * self.game_control_obj.player_level * self.player_multipliers[self.player_multiplier_index];
}


/**
* Defines what occurs when the player triggers a level up condition. Freeze both the player and the npc, then trigger the game control objects alarm 1.
*
*/
function player_level_up(){
	self.moveable = false;
	npc_disable_all(self.game_control_obj);
	self.game_control_obj.alarm[1] = game_get_speed(gamespeed_fps) * 2;
}


/*
* Resets all of the assets in a player struct (player, trackers, gates, aphids, items) according to their initial states under the classic ladybug scheme.
* 
* @arg {struct} player      | The player struct to reset assets in
* @arg {struct} pc_struct   | The player struct that defines initial conditions
* @arg {struct} item_struct | The item struct that defines initial conditions
* @arg {struct} maze_struct | The maze struct that defines initial conditions
*/
function player_level_up_classic_helper(player, pc_struct, item_struct, maze_struct){
	player_reset_classic(player.player, pc_struct);
	player_reset_trackers_classic(player.player, pc_struct);
	instances_operate_array(player.gates, instance_destroy);
	instances_operate_array(player.aphids, instance_destroy);
	instances_operate_array(player.items, instance_destroy);
	
	var items = setup_items_classic(item_struct);
	
	player.aphids = items.aphids;
	player.items = items.items;
	
	player.gates = setup_walls_gate_flaps_classic(pc_struct);
}


/**
* Resets the players position, moveable flag, and sprite information according to the classic scheme.
*
* @arg {obj   } pc_object | The player object to reset
* @arg {struct} pc_struct | The struct of initial values for the player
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


/**
* Resets the trackers in the player instance to the default values according to the classic scheme.
*
* @arg {obj   } pc_object | The player object to reset
* @arg {struct} pc_struct | The struct of initial values for the player
*/
function player_reset_trackers_classic(pc_object, pc_struct){
	pc_object.player_multiplier_index = 0;
	pc_object.count_items = get_item_count_classic(pc_struct.difficulty);
}
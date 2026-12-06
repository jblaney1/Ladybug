/*
* Author: Josh Blaney
* Year: 2026
* 
* Description:
*
*
* Functions:
* - 
*
* Dependencies
*
*/


/**
* Creates a random vegetable following the provided setup rules (struct) regarding reserved positions and with the specified optional properties (options_struct).
*
* @arg {array    } sprites        | The struct
* @arg {string   } instance_layer | The struct of options to create the veggie with 
* @arg {int,array} reserved_pos   | Positions to avoid creating the new object at
*/
function generate_random_item(sprites, instance_layer, reserved_pos){
	var max_value = global.rows * global.cols;
	var pos = irandom(max_value);
	var sprite = sprites[irandom(array_length(sprites)-1)];
	var pos_xy = convert_pos_to_xy(pos, global.offset_sprite);
	var reserve_check = (typeof(reserved_pos) == "array") ? array_contains : check_equal;
	
	while(reserve_check(reserved_pos, pos) || position_meeting(pos_xy[0], pos_xy[1], obj_item)){
		pos = irandom(max_value);
		pos_xy = convert_pos_to_xy(pos, global.offset_sprite);
	}
	
	return instance_generate_grid(obj_item,
	                              pos,
								  global.offset_sprite,
								  global.grid_origin_x,
								  global.grid_origin_y,
								  instance_layer,
								  {sprite_index: sprite});
}


/**
* Computes the number of items (aphids, letters, hearts, skulls, minus reserved pos) that are in the maze at the start of the game.
*
* @arg    {int } difficulty | The difficulty setting for the current game
* @return {real}            | The total number of items in the maze
*/
function get_item_count_classic(difficulty){
	return (global.rows * global.cols) - difficulty - 4;
}


/**
* 
*
* @arg {} |
*/
function setup_boarder(struct){	
	var offset_hor = sprite_get_width(sprite_wall_classic);
	var offset_ver = sprite_get_height(sprite_wall_classic);
	
	var height = struct.boarder_offset_bot - struct.boarder_offset_top;
	var width = struct.boarder_offset_right - struct.boarder_offset_left + offset_hor;
	
	var boarder_count_hor = round(width / offset_hor);
	var boarder_count_ver = floor(height / offset_ver);
	
	var top = array_create(boarder_count_hor);
	var bot = array_create(boarder_count_hor);
	var left = array_create(boarder_count_ver);
	var right = array_create(boarder_count_ver);
	
	// Setup Boarder
	for (var i = 0; i < boarder_count_hor; i++){
		top[i] = instance_create_layer(global.maze_origin_x + (i * offset_hor),
									   global.maze_origin_y + struct.boarder_offset_top,
									   struct.instance_layer,
									   obj_wall,
									   {sprite_index: sprite_wall_classic
										});
										   
		bot[i] = instance_create_layer(global.maze_origin_x + (i * offset_hor),
									   global.maze_origin_y + struct.boarder_offset_bot,
									   struct.instance_layer,
									   obj_wall,
									   {sprite_index: sprite_wall_classic
										});
	}
	
	for (var i = 0; i < boarder_count_ver; i++){
		var j = i + 1;
		left[i] = instance_create_layer(global.maze_origin_x + struct.boarder_offset_left,
										global.maze_origin_y + (j * offset_ver),
										struct.instance_layer,
										obj_wall,
										{sprite_index: sprite_wall_classic
										 });
										   
		right[i] = instance_create_layer(global.maze_origin_x + struct.boarder_offset_right,
										 global.maze_origin_y + (j * offset_ver),
										 struct.instance_layer,
										 obj_wall,
										 {sprite_index: sprite_wall_classic
										  });
	}
	
	return array_concat(top, right, bot, left);
}


/**
* 
*
* @arg {} |
*/
function setup_event_harvest(veggie_count, veggie_sprites, player_struct, env, pc_struct){
	instances_operate_array(env.npc, instance_destroy);
	instances_operate_array(player_struct.gates, instance_destroy);
	instances_operate_array(player_struct.items, instance_destroy);
	instances_operate_array(player_struct.aphids, instance_destroy);
	player_struct.gates = setup_walls_gate_flaps_classic(pc_struct);
	
	var veggies = array_create(veggie_count);
	for (var i = 0; i < veggie_count; i++){
		veggies[i] = generate_random_item(veggie_sprites, pc_struct.instance_layer, pc_struct.pos);
	}
	
	timer_reset(env.timer);
	
	player_struct.player.moveable = true;
	player_struct.player.count_items = self.harvest_veggie_count;
	player_reset_classic(player_struct.player, pc_struct);
	return veggies;
}


/**
* 
*
* @arg {} |
*/
function setup_items_classic(struct){
	var item_pos = setup_reserved_pos(struct);
	
	return {
		aphids: setup_items_aphids(struct, item_pos),
		items:  setup_items_powerups_classic(struct, item_pos)
	};
}


/**
* 
*
* @arg {} |
*/
function setup_items_aphids(struct, item_pos){
	var k, m, offset_x, offset_y;
	var reserved_pos = array_concat(struct.reserved_pos, item_pos);
	var pos_count = global.rows * global.cols;
	var instances = array_create(pos_count - array_length(reserved_pos));
	var options = {sprite_index: sprite_aphid};
	var i = 0, j = 0;
	
	while ( i < pos_count){
		if (!array_contains(reserved_pos, i)){
			instances[j] = instance_generate_grid(obj_item,
			                                      i,
												  global.offset_sprite,
												  global.grid_origin_x,
												  global.grid_origin_y,
												  struct.instance_layer,
												  options);
			j++;
		}
		i++;
	}
	
	return instances;
}


/**
* 
*
* @arg {} |
*/
function setup_items_powerups_classic(struct, item_pos){
	var offset_x, offset_y;
	var items = array_create(struct.powerup_count + struct.difficulty, sprite_skull);
	var instances_items = array_create(struct.powerup_count + struct.difficulty);
	
	var items_harvest = [
		sprite_item_H,
		sprite_item_R,
		sprite_item_V,
		sprite_item_S,
		sprite_item_T
	];
	
	var items_extra = [
		sprite_item_X,
		sprite_item_T,
		sprite_item_R
	];
	
	var items_shared = [
		sprite_item_A,
		sprite_item_E
	];
	
	for (var i = 0; i < 3; i++) {
		items[i] = sprite_item_heart;
	}
	
	items[3] = items_harvest[irandom(array_length(items_harvest)-1)];
	items[4] = items_extra[irandom(array_length(items_extra)-1)];
	items[5] = items_shared[irandom(array_length(items_shared)-1)];
	
	var len = array_length(item_pos);
	for (var i = 0; i < len; i++){												   
		instances_items[i] = instance_generate_grid(obj_item,
		                                            item_pos[i],
													global.offset_sprite,
													global.grid_origin_x,
													global.grid_origin_y,
													struct.instance_layer,
													{sprite_index: items[i]});
	}
	
	return instances_items;
}


/**
* 
*
* @arg {} |
*/
function setup_items_veggie(struct){
	
	var options = {sprite_index: struct.veggie_sprites[0],
				   image_alpha:  struct.veggie_image_alpha
				   };
	
	return instance_generate_grid(obj_item,
	                              struct.reserved_pos[0],
								  global.offset_sprite,
								  global.grid_origin_x,
								  global.grid_origin_y,
								  struct.instance_layer,
								  options);
}


/**
* 
*
* @arg {} |
*/
function setup_maze_classic(struct){
	var instances_walls  = array_concat(setup_boarder(struct),
										setup_walls_gate_pins(struct.gate_pop_pos, struct.instance_layer),
										setup_walls_vertical(struct.pop_pos_v),
										setup_walls_horizontal(struct.pop_pos_h));
	
	return instances_walls
}


/**
* 
*
* @arg {} |
*/
function setup_npc_chaser(struct){
	
	var npc_level = struct.player_level - 1;
	var count_npc_chaser_speeds = array_length(struct.npc_chaser_speeds) - 1;
	var count_npc_chaser_sprites = array_length(struct.npc_chaser_sprites) - 1;
	
	var index_speed = (npc_level < count_npc_chaser_speeds) ? npc_level : count_npc_chaser_speeds;
	var index_sprite = (npc_level < count_npc_chaser_sprites) ? npc_level : count_npc_chaser_sprites;
								  
	var options = {sprite_index:		struct.npc_chaser_sprites[index_sprite],
				   npc_speed:			struct.npc_chaser_speeds[index_speed],
				   difficulty:			min(npc_level, array_length(struct.path_prob)-1),
				   aggro_dist:			struct.aggro_dist,
				   follow_path_prob:	struct.path_prob,
				   moveable:			struct.moveable,
				   move_func:			struct.move_func,
				   path_func:			struct.path_func,
				   game_control_obj:	struct.game_control_obj
				   }							  
	
	return instance_generate_grid(obj_npc_chaser,
	                              struct.pos,
								  global.offset_sprite,
								  global.grid_origin_x,
								  global.grid_origin_y,
								  struct.instance_layer,
								  options);
}


/**
* 
*
* @arg {} |
*/
function setup_player_classic(struct){
	
	var options = {env:					struct.env,
				   rail_curve:			struct.rail_curve,	
				   player_speed:		struct.player_speed,
				   sprite_index:		struct.player_sprite,
				   offset_wall:			struct.offset_wall,
				   count_items:			struct.item_count_func(struct.difficulty),
				   player_lives:		4 -	struct.difficulty,
				   player_multipliers:	struct.player_multipliers,
				   game_control_obj:	struct.game_control_obj,
				   objective_func:		struct.objective_func,
				   npc_interact_func:	struct.npc_interact_func,
				   veg_interact_func:	struct.veg_interact_func,
				   item_interact_func:	struct.item_interact_func,
				   move_func:			struct.player_move_func,
				   actions_func:		struct.player_action_funcs
				   }
	
	return instance_generate_grid(obj_player,
	                              struct.pos,
								  global.offset_sprite,
								  global.grid_origin_x,
								  global.grid_origin_y,
								  struct.instance_layer,
								  options);
}


/**
* 
*
* @arg {} |
*/
function setup_reserved_pos(struct){
	var pos = 0;
	var max_value = global.rows * global.cols;
	
	var reserved_pos = array_create(struct.powerup_count + struct.difficulty, max_value);	
	var len = array_length(reserved_pos)
	
	for (var i = 0; i < len; i++){
		pos = irandom(max_value);
		while(array_contains(struct.reserved_pos, pos) || array_contains(reserved_pos, pos)){
			pos = irandom(max_value);
		}
		reserved_pos[i] = pos;
	}
	
	return reserved_pos;
}


/**
* 
*
* @arg {} |
*/
function setup_timer_classic(struct){
	var i, pos, sprite, angle, offset_x, offset_y;
	var turns = 0;
	var count_timers = 2*struct.rows + 2*struct.cols;
	var offset_start = ceil(struct.rows/2);
	var instances_timer = array_create(count_timers);
	
	for (i = offset_start; i < offset_start+count_timers; i++){
		pos = (turns % 2) ? i % struct.rows : i % struct.cols;
		sprite = (pos == 0) ? sprite_timer_corner : sprite_timer_straight;
		
		if (sprite == sprite_timer_corner){
			turns += 1;
		}
		
		switch (turns){
			case 1: // Right side
				angle = 270;
				offset_x = struct.offset_right;
				offset_y = struct.offset_top + (struct.offset_sprite * pos);
				break;
			case 2: // Bottom
				angle = 180;
				offset_x = struct.offset_right - (struct.offset_sprite * pos);
				offset_y = struct.offset_bot;
				break;
			case 3: // Left
				angle = 90;
				offset_x = struct.offset_left;
				offset_y = struct.offset_bot - (struct.offset_sprite * pos);
				break;
			default: // Top
				angle = 0;
				offset_x = struct.offset_sprite * pos;
				offset_y = struct.offset_top;
				break;
		}
		
		instances_timer[i-offset_start] = instance_create_layer(offset_x, 
																offset_y, 
																"Instances_timer", 
																obj_timer, 
																{sprite_index:		sprite,
																 image_angle:		angle,
																 game_control_obj:	struct.game_control_obj
																 });
	}
	
	return instances_timer;
}


/**
* 
*
* @arg {} |
*/
function setup_trackers_classic(struct){	
	return {
		harvest:	setup_tracker_harvest(struct), 
		extra:		setup_tracker_extra(struct), 
		multiplier: setup_tracker_multiplier(struct)
	};
}


/**
* 
*
* @arg {} |
*/
function setup_tracker_extra(struct){
	var offset_x;
	var extra = [
		sprite_letter_E,
		sprite_letter_X,
		sprite_letter_T,
		sprite_letter_R,
		sprite_letter_A
	];
	
	var instances_extra = array_create(array_length(extra)); 
	
	var len = array_length(extra);
	for (var i = 0; i < len; i++){
		offset_x = struct.offset_x * i + struct.offset_mid;
		instances_extra[i] = instance_create_layer(offset_x, 
												   struct.offset_y, 
												   "Instances_banner", 
												   obj_item, 
												   {sprite_index:	extra[i],
													image_alpha:	0.25
													});
	}
	
	return instances_extra;
}


/**
* 
*
* @arg {} |
*/
function setup_tracker_harvest(tracker_struct){
	var offset_x;
	var harvest = [
		sprite_letter_H, 
		sprite_letter_A, 
		sprite_letter_R,
		sprite_letter_V,
		sprite_letter_E,
		sprite_letter_S,
		sprite_letter_T
	];
	
	var instances_harvest = array_create(array_length(harvest));
	
	var len = array_length(harvest);
	for (var i = 0; i < len; i++){
		offset_x = tracker_struct.offset_x * i + tracker_struct.offset_left;
		instances_harvest[i] = instance_create_layer(offset_x, 
													 tracker_struct.offset_y, 
													 "Instances_banner", 
													 obj_item, 
													 {sprite_index: harvest[i],
													  image_alpha:	0.25
													  });
	}
	
	return instances_harvest;
}


/**
* 
*
* @arg {} |
*/
function setup_tracker_multiplier(tracker_struct){
	var offset_x;
	var multiplier = [
		sprite_letter_X,
		sprite_letter_2,
		sprite_letter_X,
		sprite_letter_3,
		sprite_letter_X,
		sprite_letter_5
	];
	
	var instances_multiplier = array_create(array_length(multiplier));
	
	var multiplier_offset = -16;
	var len = array_length(multiplier);
	for (var i = 0; i < len; i++){
		if ((i+1) % 2 == 1){
			multiplier_offset += 16;
		}
		offset_x = tracker_struct.offset_x * i + tracker_struct.offset_right + multiplier_offset;
		instances_multiplier[i] = instance_create_layer(offset_x, 
														tracker_struct.offset_y, 
														"Instances_banner", 
														obj_item, 
														{sprite_index:	multiplier[i],
														 image_alpha:	0.25
														 });
	}
	
	return instances_multiplier;
}


/**
* 
*
* @arg {} |
*/
function setup_walls_horizontal(populator){
	var row, col, pos_x, pos_y, offset_x, offset_y;
	var offset_col = global.cols - 1;
	var width = sprite_get_width(sprite_wall_classic);
	var section_count = round(sprite_get_width(sprite_ladybug) / width) + 2;
	
	var options = {sprite_index:	sprite_wall_classic,
				   solid:			true
				   };
	
	var len = array_length(populator);
	var walls = array_create(len * section_count);
	
	for (var i = 0; i < len; i++){
		col = populator[i] % offset_col;
		row = floor(populator[i] / offset_col);
		
		offset_y = global.offset_sprite * row;
		offset_x = global.offset_sprite * col;
		
		for (var j = 0; j < section_count; j++){
			pos_x = global.maze_origin_x + offset_x;
			pos_y = global.maze_origin_y + global.offset_sprite + offset_y;
			if (instance_place(pos_x, pos_y, obj_wall) == noone){
				walls[i * section_count + j] = instance_create_layer(pos_x, 
																	 pos_y, 
																	 "Instances_game", 
																	 obj_wall, 
																	 options);
			}
			offset_x += width;
		}
	}
	
	return walls;
}


/**
* 
*
* @arg {} |
*/
function setup_walls_gate_flaps(populator_pos, populator_dir, instance_layer, move_func){
	
	var len = array_length(populator_pos);
	var instances = array_create(len);
	
	for (var i = 0; i < len; i++){
		instances[i] = instance_generate_grid(obj_wall,
		                                      populator_pos[i],
											  global.offset_sprite,
											  global.maze_origin_x + sprite_get_width(sprite_wall_classic) / 2,
											  global.maze_origin_y + sprite_get_height(sprite_wall_classic) / 2,
											  instance_layer,
											  {moveable:		true,
											   sprite_index:	sprite_gate_flap,
											   image_angle:		populator_dir[i],
											   move_func:		move_func
											   });	
	}
	
	return instances;
}


/**
*
*
*/
function setup_walls_gate_flaps_classic(struct){
	return setup_walls_gate_flaps(struct.gate_pop_pos, 
	                              struct.gate_pop_dir,
								  struct.instance_layer,
								  struct.gate_move_func);	
}


/**
* 
*
* @arg {} |
*/
function setup_walls_gate_pins(populator, instance_layer){							
	var options = {sprite_index:	sprite_gate_pin};
	
	return instance_generate_grid(obj_wall,
	                              populator,
								  global.offset_sprite,
								  global.maze_origin_x + sprite_get_width(sprite_wall_classic) / 2,
								  global.maze_origin_y + sprite_get_height(sprite_wall_classic) / 2,
								  instance_layer,
								  options);
}


/**
* 
*
* @arg {} |
*/
function setup_walls_vertical(populator){
	var row, col, offset, offset_x, offset_y, pos_x, pos_y;
	var offset_col = global.cols - 1;
	var height = sprite_get_height(sprite_wall_classic);
	var section_count = round(sprite_get_height(sprite_ladybug) / height) + 2;
	var len = array_length(populator);
	var vertical_walls = array_create(len * section_count);
	
	for (var i = 0; i < len; i++){
		col = populator[i] % offset_col + 1;
		row = floor(populator[i] / offset_col);
		
		offset_y = global.offset_sprite * row;
		offset_x = global.offset_sprite * col;
		
		for (var j = 0; j < section_count; j++){
			pos_x = global.maze_origin_x + offset_x;
			pos_y = global.maze_origin_y + offset_y;
			if (instance_place(pos_x, pos_y, obj_wall) == noone){
				vertical_walls[i * section_count + j] = instance_create_layer(pos_x,
																			  pos_y,
																			  "Instances_game",
																			  obj_wall,
																			  {sprite_index:	sprite_wall_classic,
																			   solid:			true
																			   });
			}
			offset_y += height;
		}
	}
	
	return vertical_walls;
}
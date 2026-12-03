/*
* Author: Josh Blaney
* Year: 2026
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
function check_for_wall(xpos, ypos){
	return position_meeting(xpos, ypos, obj_wall);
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
function generate_random_veggie(items_struct){
	var max_value = items_struct.rows * items_struct.cols;
	var position = irandom(max_value);
	var sprite = irandom(array_length(items_struct.veggie_sprites)-1);
	
	while(items_struct.reserved_positions[1] == position){
		position = irandom(max_value);
	}
	
	var offset_x = (position % items_struct.rows) * items_struct.offset_sprite;
	var offset_y = floor(position / items_struct.cols) * items_struct.offset_sprite;
	
	return instance_create_layer(items_struct.origin_x + offset_x, 
								 items_struct.origin_y + offset_y, 
								 "Instances_game", 
								 obj_item, 
								 {sprite_index:	items_struct.veggie_sprites[sprite],
								  image_alpha:	items_struct.veggie_image_alpha
								  });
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
function get_item_count(pc_struct){
	return (pc_struct.rows * pc_struct.cols) - pc_struct.difficulty - 4;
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
function setup_boarder(maze_struct){	
	var offset_hor = sprite_get_width(sprite_wall_classic);
	var offset_ver = sprite_get_height(sprite_wall_classic);
	
	var height = maze_struct.boarder_offset_bot - maze_struct.boarder_offset_top;
	var width = maze_struct.boarder_offset_right - maze_struct.boarder_offset_left + offset_hor;
	
	var boarder_count_hor = round(width / offset_hor);
	var boarder_count_ver = floor(height / offset_ver);
	
	var top = array_create(boarder_count_hor);
	var bot = array_create(boarder_count_hor);
	var left = array_create(boarder_count_ver);
	var right = array_create(boarder_count_ver);
	
	// Setup Boarder
	for (var i = 0; i < boarder_count_hor; i++){
		top[i] = instance_create_layer(maze_struct.origin_x + (i * offset_hor),
									   maze_struct.origin_y + maze_struct.boarder_offset_top,
									   "Instances_game",
									   obj_wall,
									   {sprite_index: sprite_wall_classic
										});
										   
		bot[i] = instance_create_layer(maze_struct.origin_x + (i * offset_hor),
									   maze_struct.origin_y + maze_struct.boarder_offset_bot,
									   "Instances_game",
									   obj_wall,
									   {sprite_index: sprite_wall_classic
										});
	}
	
	for (var i = 0; i < boarder_count_ver; i++){
		var j = i + 1;
		left[i] = instance_create_layer(maze_struct.origin_x + maze_struct.boarder_offset_left,
										maze_struct.origin_y + (j * offset_ver),
										"Instances_game",
										obj_wall,
										{sprite_index: sprite_wall_classic
										 });
										   
		right[i] = instance_create_layer(maze_struct.origin_x + maze_struct.boarder_offset_right,
										 maze_struct.origin_y + (j * offset_ver),
										 "Instances_game",
										 obj_wall,
										 {sprite_index: sprite_wall_classic
										  });
	}
	
	return array_concat(top, right, bot, left);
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
function setup_event_harvest(player_struct, env, maze_struct, pc_struct){
	instances_operate_array(env.npc, instance_destroy);
	instances_operate_array(player_struct.gates, instance_destroy);
	instances_operate_array(player_struct.items, instance_destroy);
	instances_operate_array(player_struct.aphids, instance_destroy);
	player_struct.gates = setup_gate_flaps(maze_struct);
	
	var veggies = array_create(self.harvest_veggie_start);
	for (var i = 0; i < self.harvest_veggie_start; i++){
		veggies[i] = generate_random_veggie(self.items_struct);
	}
	
	timer_reset(env.timer);
	
	player_struct.player.moveable = true;
	player_struct.player.count_items = self.harvest_veggie_count;
	player_reset_classic(player_struct.player, pc_struct);
	return veggies;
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
function setup_items_classic(items_struct){
	var item_positions = setup_reserved_positions(items_struct);
	
	return {
		aphids: setup_items_aphids(items_struct, item_positions),
		items:  setup_items_powerups_classic(items_struct, item_positions)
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
function setup_items_aphids(items_struct, item_positions){
	var k, m, offset_x, offset_y;
	var reserved_positions = array_concat(items_struct.reserved_positions, item_positions);
	var instances_aphids = array_create((items_struct.rows * items_struct.cols) - array_length(reserved_positions));
	
	k = 0;
	m = 0;
	for (var i = 0; i < items_struct.rows; i++){
		offset_y = i * items_struct.offset_sprite;
		for (var j = 0; j < items_struct.cols; j++){
			if (!array_contains(reserved_positions, k)){
				offset_x = j * items_struct.offset_sprite;
				instances_aphids[m] = instance_create_layer(items_struct.origin_x + offset_x, 
															items_struct.origin_y + offset_y, 
															"Instances_game", 
															obj_item, 
															{sprite_index: sprite_aphid});
				m += 1;
			}
			k += 1;
		}
	}
	
	return instances_aphids;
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
function setup_items_powerups_classic(items_struct, item_positions){
	var offset_x, offset_y;
	var items = array_create(items_struct.powerup_count + items_struct.difficulty, sprite_skull);
	var instances_items = array_create(items_struct.powerup_count + items_struct.difficulty);
	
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
	
	for (var i = 0; i < array_length(item_positions); i++){
		offset_x = (item_positions[i] % items_struct.rows) * items_struct.offset_sprite;
		offset_y = floor(item_positions[i] / items_struct.cols) * items_struct.offset_sprite;
		
		instances_items[i] = instance_create_layer(items_struct.origin_x + offset_x, 
												   items_struct.origin_y + offset_y, 
												   "Instances_game", 
												   obj_item,
												   {sprite_index: items[i]});
	}
	
	return instances_items;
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
function setup_items_veggie(items_struct){
	var offset_x = (items_struct.reserved_positions[0] % items_struct.rows) * items_struct.offset_sprite;
	var offset_y = floor(items_struct.reserved_positions[0] / items_struct.cols) * items_struct.offset_sprite;
	
	return instance_create_layer(items_struct.origin_x + offset_x, 
								 items_struct.origin_y + offset_y, 
								 "Instances_game", 
								 obj_item, 
								 {sprite_index: items_struct.veggie_sprites[0],
								  image_alpha:	items_struct.veggie_image_alpha
								  });	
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
function setup_maze_classic(maze_struct){
	var instances_walls  = array_concat(setup_boarder(maze_struct),
										setup_walls_gate_pins(maze_struct),
										setup_walls_vertical(maze_struct),
										setup_walls_horizontal(maze_struct));
	
	return instances_walls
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
function setup_npc_chaser(npc_struct){
	
	var offset_x = (npc_struct.position % npc_struct.rows) * npc_struct.offset_sprite;
	var offset_y = floor(npc_struct.position / npc_struct.cols) * npc_struct.offset_sprite;
	
	var npc_level = npc_struct.player_level - 1;
	var count_npc_chaser_speeds = array_length(npc_struct.npc_chaser_speeds) - 1;
	var count_npc_chaser_sprites = array_length(npc_struct.npc_chaser_sprites) - 1;
	
	var index_speed = (npc_level < count_npc_chaser_speeds) ? npc_level : count_npc_chaser_speeds;
	var index_sprite = (npc_level < count_npc_chaser_sprites) ? npc_level : count_npc_chaser_sprites;
	
	var npc_start_x = npc_struct.origin_x + offset_x;
	var npc_start_y = npc_struct.origin_y + offset_y;
	
	return instance_create_layer(npc_start_x, 
								 npc_start_y, 
								 "Instances_game", 
								 obj_npc_chaser, 
								 {start_x:			npc_start_x,
								  start_y:			npc_start_y,
								  origin_x:			npc_struct.origin_x,
								  origin_y:			npc_struct.origin_y,
								  sprite_index:		npc_struct.npc_chaser_sprites[index_sprite],
								  npc_speed:		npc_struct.npc_chaser_speeds[index_speed],
								  difficulty:		min(npc_level, array_length(npc_struct.path_prob)-1),
								  aggro_dist:		npc_struct.aggro_dist,
								  follow_path_prob:	npc_struct.path_prob,
								  moveable:			npc_struct.moveable,
								  move_func:		npc_struct.move_func,
								  path_func:		npc_struct.path_func,
								  game_control_obj:	npc_struct.game_control_obj
								  });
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
function setup_player(pc_struct){
	
	var offset_x = (pc_struct.position % pc_struct.rows) * pc_struct.offset_sprite;
	var offset_y = floor(pc_struct.position / pc_struct.cols) * pc_struct.offset_sprite;
	
	var pc_start_x = pc_struct.origin_x + offset_x;
	var pc_start_y = pc_struct.origin_y + offset_y;
	
	return instance_create_layer(pc_start_x, 
								 pc_start_y, 
								 "Instances_game", 
								 obj_player, 
								 {start_x:				pc_start_x,
								  start_y:				pc_start_y,
								  env:					pc_struct.env,
								  origin_x:				pc_struct.origin_x,
								  origin_y:				pc_struct.origin_y,
								  rail_curve:			pc_struct.rail_curve,	
								  player_speed:			pc_struct.player_speed,
								  sprite_index:			pc_struct.player_sprite,
								  offset_wall:			pc_struct.offset_wall,
								  offset_sprite:		pc_struct.offset_sprite,
								  count_items:			get_item_count(pc_struct),
								  player_lives:			4 -	pc_struct.difficulty,
								  player_multipliers:	pc_struct.player_multipliers,
								  game_control_obj:		pc_struct.game_control_obj,
								  objective_func:		pc_struct.objective_func,
								  npc_interact_func:	pc_struct.npc_interact_func,
								  veg_interact_func:	pc_struct.veg_interact_func,
								  item_interact_func:	pc_struct.item_interact_func,
								  move_func:			pc_struct.player_move_func,
								  actions_func:			pc_struct.player_action_funcs
								  });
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
function setup_reserved_positions(items_struct){
	var position = 0;
	var max_value = items_struct.rows * items_struct.cols;
	
	var item_positions = array_create(items_struct.powerup_count + items_struct.difficulty, max_value);	
	for (var i = 0; i < array_length(item_positions); i++){
		position = irandom(max_value);
		while(array_contains(items_struct.reserved_positions, position) || array_contains(item_positions, position)){
			position = irandom(max_value);
		}
		item_positions[i] = position;
	}
	
	return item_positions;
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
function setup_timer(timer_struct){
	var i, position, sprite, angle, offset_x, offset_y;
	var turns = 0;
	var count_timers = 2*timer_struct.rows + 2*timer_struct.cols;
	var offset_start = ceil(timer_struct.rows/2);
	var instances_timer = array_create(count_timers);
	
	for (i = offset_start; i < offset_start+count_timers; i++){
		position = (turns % 2) ? i % timer_struct.rows : i % timer_struct.cols;
		sprite = (position == 0) ? sprite_timer_corner : sprite_timer_straight;
		
		if (sprite == sprite_timer_corner){
			turns += 1;
		}
		
		switch (turns){
			case 1: // Right side
				angle = 270;
				offset_x = timer_struct.offset_right;
				offset_y = timer_struct.offset_top + (timer_struct.offset_sprite * position);
				break;
			case 2: // Bottom
				angle = 180;
				offset_x = timer_struct.offset_right - (timer_struct.offset_sprite * position);
				offset_y = timer_struct.offset_bot;
				break;
			case 3: // Left
				angle = 90;
				offset_x = timer_struct.offset_left;
				offset_y = timer_struct.offset_bot - (timer_struct.offset_sprite * position);
				break;
			default: // Top
				angle = 0;
				offset_x = timer_struct.offset_sprite * position;
				offset_y = timer_struct.offset_top;
				break;
		}
		
		instances_timer[i-offset_start] = instance_create_layer(offset_x, 
																offset_y, 
																"Instances_timer", 
																obj_timer, 
																{sprite_index:			sprite,
																 image_angle:			angle,
																 game_control_obj:	timer_struct.game_control_obj
																 });
	}
	
	return instances_timer;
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
function setup_trackers_classic(tracker_struct){	
	return {
		harvest:	setup_tracker_harvest(tracker_struct), 
		extra:		setup_tracker_extra(tracker_struct), 
		multiplier: setup_tracker_multiplier(tracker_struct)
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
function setup_tracker_extra(tracker_struct){
	var offset_x;
	var extra = [
		sprite_letter_E,
		sprite_letter_X,
		sprite_letter_T,
		sprite_letter_R,
		sprite_letter_A
	];
	
	var instances_extra = array_create(array_length(extra)); 
	
	for (var i = 0; i < array_length(extra); i++){
		offset_x = tracker_struct.offset_x * i + tracker_struct.offset_mid;
		instances_extra[i] = instance_create_layer(offset_x, 
												   tracker_struct.offset_y, 
												   "Instances_banner", 
												   obj_item, 
												   {sprite_index:	extra[i],
													image_alpha:	0.25
													});
	}
	
	return instances_extra;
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
	
	for (var i = 0; i < array_length(harvest); i++){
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


/*
*
* 
*
* inputs:
* -
* outputs:
* -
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
	for (var i = 0; i < array_length(multiplier); i++){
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


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function setup_walls_horizontal(maze_struct){
	var row, col, offset_x, offset_y, pos_x, pos_y;
	var offset_col = maze_struct.cols - 1;
	var width = sprite_get_width(sprite_wall_classic);
	var section_count = round(sprite_get_width(sprite_ladybug) / width) + 2;
	var horizontal_walls = array_create(array_length(maze_struct.populator_h) * section_count);
	
	for (var i = 0; i < array_length(maze_struct.populator_h); i++){
		col = maze_struct.populator_h[i] % offset_col;
		row = floor(maze_struct.populator_h[i] / offset_col);
		
		offset_y = maze_struct.offset_sprite * row;
		offset_x = maze_struct.offset_sprite * col;
		
		for (var j = 0; j < section_count; j++){
			pos_x = maze_struct.origin_x + offset_x;
			pos_y = maze_struct.origin_y + maze_struct.offset_sprite + offset_y;
			if (instance_place(pos_x, pos_y, obj_wall) == noone){
				horizontal_walls[i * section_count + j] = instance_create_layer(pos_x, 
																				pos_y, 
																				"Instances_game", 
																				obj_wall, 
																				{sprite_index:	sprite_wall_classic,
																				 solid:			true
																				 });
			}
			offset_x += width;
		}
	}
	
	return horizontal_walls;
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
function setup_walls_gate_flaps(maze_struct){
	var k, offset_x, offset_y;
	
	var positions_gates = array_create((maze_struct.rows - 1) * (maze_struct.cols - 1), 0);
	var instances_gates = array_create(array_length(maze_struct.populator_g));
	
	for (var i = 0; i < array_length(maze_struct.populator_g); i++){
		positions_gates[maze_struct.populator_g[i]] = 1;
	}
	
	k = 0;
	for (var i = 0; i < maze_struct.rows - 1; i++){
		offset_y = i * maze_struct.offset_sprite;
		for (var j = 0; j < maze_struct.cols - 1; j++){
			if (positions_gates[i * (maze_struct.rows - 1) + j] == 1){
				offset_x = (j + 1) * maze_struct.offset_sprite;
				instances_gates[k] = instance_create_layer(maze_struct.gate_origin_x + offset_x, 
														   maze_struct.gate_origin_y + offset_y, 
														   "Instances_game", 
														   obj_wall, 
														   {moveable:		true,
															sprite_index:	sprite_gate_flap,
															image_angle:	maze_struct.populator_g_spin[k],
															move_func:		maze_struct.gate_move_func
															});
				k += 1;
			}
		}
	}
	
	return instances_gates;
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
function setup_walls_gate_pins(maze_struct){
	var offset_x, offset_y;
	
	var positions_gates = array_create((maze_struct.rows - 1) * (maze_struct.cols - 1), 0);
	var instances_gate_pins = array_create(array_length(positions_gates));
	
	for (var i = 0; i < array_length(maze_struct.populator_g); i++){
		positions_gates[maze_struct.populator_g[i]] = 1;
	}
	
	for (var i = 0; i < maze_struct.rows - 1; i++){
		offset_y = i * maze_struct.offset_sprite;
		for (var j = 0; j < maze_struct.cols - 1; j++){
			if (positions_gates[i * (maze_struct.rows - 1) + j] == 1){
				offset_x = (j + 1) * maze_struct.offset_sprite;
				instances_gate_pins[i] = instance_create_layer(maze_struct.gate_origin_x + offset_x, 
															   maze_struct.gate_origin_y + offset_y, 
															   "Instances_game", 
															   obj_wall, 
															   {sprite_index:	sprite_gate_pin});
			}
		}
	}
	
	return instances_gate_pins;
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
function setup_walls_vertical(maze_struct){
	var row, col, offset, offset_x, offset_y, pos_x, pos_y;
	var offset_col = maze_struct.cols - 1;
	var height = sprite_get_height(sprite_wall_classic);
	var section_count = round(sprite_get_height(sprite_ladybug) / height) + 2;
	var vertical_walls = array_create(array_length(maze_struct.populator_v) * section_count);
	
	for (var i = 0; i < array_length(maze_struct.populator_v); i++){
		col = maze_struct.populator_v[i] % offset_col + 1;
		row = floor(maze_struct.populator_v[i] / offset_col);
		
		offset_y = maze_struct.offset_sprite * row;
		offset_x = maze_struct.offset_sprite * col;
		
		for (var j = 0; j < section_count; j++){
			pos_x = maze_struct.origin_x + offset_x;
			pos_y = maze_struct.origin_y + offset_y;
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
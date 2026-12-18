/*
* Author: Josh Blaney
* Year: 2026
* 
* Description:
*
*
* Functions:
* - generate_random_item(sprites, instance_layer, reserved_pos)
* - get_item_count_classic(difficulty)
* - setup_event_harvest_classic(veggie_count, veggie_sprites, player_struct, env, pc_struct)
* - setup_item(sprite, pos, alpha, instance_layer)
* - setup_item_pos(item_count, reserved_pos)
* - setup_items_aphids(reserved_pos, instance_layer)
* - setup_items_classic(struct)
* - setup_items_powerups_classic(struct, item_pos)
* - setup_maze(pos_gates, pos_vert, pos_horz, instance_layer)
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
* Sets the initial maze configuration during a harvest event in the classic version of Ladybug, disabling aphids and items, and creating random veggies throughout the maze.
*
* @arg    {int   } veggie_count   | The number of veggies to create at the start of the harvest event
* @arg    {array } veggie_sprites | The sprites to allow for the random veggies
* @arg    {struct} player_struct  | The game object struct for the player that has triggered the event
* @arg    {struct} env            | The environment structure for the current maze
* @arg    {struct} pc_struct      | The initial player setup struct to use for positioning
* @return {array } veggies        | An array of item instances with veggie sprites
*/
function setup_event_harvest_classic(veggie_count, veggie_sprites, player_struct, env, pc_struct){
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
* Creates an item with a sprite (sprite, alpha) at the provided grid position (pos) in the provided instance layer.
*
* @arg    {asset } sprite         | The sprite to give the item instance
* @arg    {int   } pos            | The grid position of the item instance
* @arg    {real  } alpha          |
* @arg    {string} instance_layer |
* @return {asset } instance       |
*/
function setup_item(sprite, pos, alpha, instance_layer){
	
	var options = {sprite_index: sprite,
				   image_alpha:  alpha
				   };
	
	return instance_generate_grid(obj_item,
	                              pos,
								  global.offset_sprite,
								  global.grid_origin_x,
								  global.grid_origin_y,
								  instance_layer,
								  options);
}


/**
* Creates an array of item positions that are randomly distributed in the grid while avoiding reserved positions (reserved_pos)
*
* @arg    {int  } item_count   | The number of items to position
* @arg    {array} reserved_pos | The currently/previously reserved positions
* @return {array} items_pos    | The positions of the items
*/
function setup_item_pos(item_count, reserved_pos){
	var pos = 0;
	var max_value = global.rows * global.cols;
	
	var items_pos = array_create(item_count, max_value);	
	var len = array_length(items_pos)
	
	for (var i = 0; i < len; i++){
		pos = irandom(max_value);
		while(array_contains(items_pos, pos) || array_contains(reserved_pos, pos)){
			pos = irandom(max_value);
		}
		items_pos[i] = pos;
	}
	
	return items_pos;
}


/**
* Creates an array of item instances with aphid sprites in the specified instance layer (instance_layer) while avoiding any reserved positions specified (reserved_pos).
*
* @arg    {array } reserved_pos   | Positions to avoid generating aphids at
* @arg    {string} instance_layer | The instance layer to put the instances in
* @return {array } instances      | The generated item instances
*/
function setup_items_aphids(reserved_pos, instance_layer){
	var k, m, offset_x, offset_y;
	var pos_count = global.rows * global.cols;
	var instances = array_create(pos_count - array_length(reserved_pos));
	var j = 0;
	
	for (var i = 0; i < pos_count; i++){
		if (!array_contains(reserved_pos, i)){
			instances[j] = setup_item(sprite_aphid, i, 1, instance_layer);
			j++;
		}
	}
	
	return instances;
}


/**
* Creates the collectible items for the environment including the aphids and powerup items.
*
* @arg    {struct} struct | The structure to use for initial positioning and reserved positioning
* @return {struct}        | A structure of arrays of instances {aphids: , items:}
*/
function setup_items_classic(struct){
	var item_pos = setup_item_pos(struct.powerup_count + global.difficulty, struct.reserved_pos);
	var reserved_pos = array_concat(item_pos, struct.reserved_pos);
	
	return {
		aphids: setup_items_aphids(reserved_pos, struct.instance_layer),
		items:  setup_items_powerups_classic(struct, item_pos)
	};
}


/**
* Creates the powerup items according to the rules in the classic Ladybug, one letter from HARVEST, EXTRA, and one letter shared by both words; plus three hearts and skulls equal to the difficulty of the game.
*
* @arg    {struct} struct    | The setup struct with instance_layer, difficult, and powerup_count
* @arg    {array } items_pos  | The positions to generate the items at. Order is hearts, harvest, extra, shared, skulls
* @return {array } instances | An array of the generated instances
*/
function setup_items_powerups_classic(struct, items_pos){
	var offset_x, offset_y;
	var items = array_create(struct.powerup_count + global.difficulty, sprite_skull);
	var instances = array_create(struct.powerup_count + global.difficulty);
	
	var harvest = [
		sprite_item_H,
		sprite_item_R,
		sprite_item_V,
		sprite_item_S,
		sprite_item_T
	];
	
	var extra = [
		sprite_item_X,
		sprite_item_T,
		sprite_item_R
	];
	
	var shared = [
		sprite_item_A,
		sprite_item_E
	];
	
	for (var i = 0; i < 3; i++) {
		items[i] = sprite_item_heart;
	}
	
	items[3] = harvest[irandom(array_length(harvest)-1)];
	items[4] = extra[irandom(array_length(extra)-1)];
	items[5] = shared[irandom(array_length(shared)-1)];
	
	var len = array_length(items_pos);
	for (var i = 0; i < len; i++){		
		instances[i] = setup_item(items[i], items_pos[i], 1, struct.instance_layer);
	}
	
	return instances;
}


/**
* Creates a complete maze according to the global maze origins and rows/cols using the provided populator arrays.
*
* @arg    {array } pos_gates      | An array in ints specifying gate positions
* @arg    {array } pos_vert       | An array of ints specifying verical wall positions
* @arg    {array } pos_horz       | An array of ints specifying horizontal wall positions
* @arg    {string} instance_layer | The instance layer to create the walls in
* @return {array }                | An array of all the generated wall instances
*/
function setup_maze(pos_gates, pos_vert, pos_horz, instance_layer){
	return array_concat(setup_walls_boarder(global.maze_origin_x,
	                                        global.maze_origin_y,
											global.maze_origin_x + (global.cols * global.offset_sprite),
											global.maze_origin_y + (global.rows * global.offset_sprite),
											sprite_wall_classic,
											instance_layer,
											{sprite_index: sprite_wall_classic}),
					    setup_walls_gate_pins(pos_gates, instance_layer),
						setup_walls_vertical(pos_vert),
						setup_walls_horizontal(pos_horz));
}


/**
* 
*
* @arg {} |
*/
function setup_npc_chaser_classic(struct){
	
	var level = struct.player_level - 1;
	var count_speeds = array_length(struct.speeds) - 1;
	var count_sprites = array_length(struct.sprites) - 1;
	
	var index_speed = (level < count_speeds) ? level : count_speeds;
	var index_sprite = (level < count_sprites) ? level : count_sprites;
	
	var options = {sprite_index:		struct.sprites[index_sprite],
		           npc_speed:			struct.speeds[index_speed],
				   difficulty:			min(struct.player_level-1, array_length(struct.path_prob)-1),
				   aggro_dist:			struct.aggro_dist,
				   follow_path_prob:	struct.path_prob,
				   moveable:			struct.moveable,
				   move_func:			struct.move_func,
				   path_func:			struct.path_func,
				   game_control_obj:	struct.game_control_obj,
				   target:				struct.target
				   };
								  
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
*
*/
function setup_walls_boarder(left_x, top_y, right_x, bot_y, sprite, instance_layer, options_struct){
	var offset_x = sprite_get_width(sprite);
	var offset_y = sprite_get_height(sprite);
	
	var sections_x = floor((right_x - left_x) / offset_x)+1;
	var sections_y = floor((bot_y - top_y) / offset_y);
	
	var walls = array_create(2*sections_x + 2*sections_y);
	var array_offset = 2*sections_x;
	
	for (var i = 0; i < sections_x; i++){
		walls[i           ] = instance_generate(obj_wall,
		                                        left_x + i * offset_x,
												top_y,
												instance_layer,
												options_struct);
		walls[i+sections_x] = instance_generate(obj_wall,
		                                        left_x + i * offset_x,
												bot_y,
												instance_layer,
												options_struct);
	}
	
	for (var i = 0; i < sections_y; i++){
		walls[i+array_offset           ] = instance_generate(obj_wall,
		                                                     left_x,
															 top_y + i * offset_y,
															 instance_layer,
															 options_struct);
		walls[i+array_offset+sections_y] = instance_generate(obj_wall,
		                                                     right_x,
															 top_y + i * offset_y,
															 instance_layer,
															 options_struct);
	}
	
	return walls;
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
																			  {sprite_index:	sprite_wall_classic});
			}
			offset_y += height;
		}
	}
	
	return vertical_walls;
}
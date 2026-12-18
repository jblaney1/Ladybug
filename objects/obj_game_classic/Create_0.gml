
global.debug = false;
global.difficulty = 4;
global.debounce_time = 0.2;
global.maze_grid = {dirs: array_create(0)};
global.rows = self.maze_rows;
global.cols = self.maze_cols;
global.offset_sprite = self.offset_sprite;
global.maze_origin_x = self.maze_origin_x;
global.maze_origin_y = self.maze_origin_y;
global.grid_origin_x = self.maze_origin_x + sprite_get_width(sprite_wall_classic) + sprite_get_width(self.player_sprite) / 2;
global.grid_origin_y = self.maze_origin_y + sprite_get_height(sprite_wall_classic) + sprite_get_height(self.player_sprite) / 2;

// Player Information
self.players       = array_create(self.player_count);
self.player_scores = array_create(self.player_count, 0);
self.player_deaths = array_create(self.player_count, 0);

// Banner Information
self.banner_top_colors = [global.colors_harvest, global.colors_extra, global.colors_multiplier];
self.banner_bot_colors = global.colors_banner_classic;

self.banner_offsets_x = array_create(self.banner_sections,0);
self.banner_offsets_y = [
	self.banner_height + 2*self.banner_separator_y + self.maze_height,
	2*self.banner_height + 3*self.banner_separator_y + self.maze_height
];

self.banner_section_width = self.banner_width / self.banner_sections;
self.banner_text_offset_x = self.banner_section_width / 2;
self.banner_text_offset_y = self.banner_height / 2;
for (var i = 0; i < self.banner_sections; i++){
	self.banner_offsets_x[i] = self.banner_section_width * i;
}


/*
* Environment Construction
*/

self.items_struct = {
	powerup_count:			self.powerup_count,
	instance_layer:			self.item_instance_layer,
	reserved_pos:			[self.npc_chaser_pos, self.player_pos, 104, 115],
	veggie_sprites:			self.veggie_sprites,
	veggie_sprite_count:	array_length(self.veggie_sprites),
	veggie_image_alpha:		1
};

self.maze_struct = {
	pos_horz:				self.maze_pop_h,
	pos_vert:				self.maze_pop_v,
	gate_pos:				self.gate_pop_pos,
	grid_act_eval_func:		self.maze_grid_act_func,
	grid_count_act:			self.maze_grid_count_act,
	count_actions:			0,
	instance_layer:			self.maze_instance_layer
	};

self.timer_struct = {
	rows:				self.timer_rows,
	cols:				self.timer_cols,
	offset_top:			self.timer_offset_top,
	offset_bot:			self.timer_offset_bot,
	offset_right:		self.timer_offset_right,
	offset_left:		self.timer_offset_left,
	offset_sprite:		self.timer_offset_sprite,
	game_control_obj:	obj_game_classic
};

self.tracker_struct = {
	offset_x:		self.track_offset_x,
	offset_y:		self.track_offset_y,
	offset_left:	self.track_offset_left,
	offset_mid:		self.track_offset_mid,
	offset_right:	self.track_offset_right
};

self.npc_struct = {
	pos:				self.npc_chaser_pos,
	player_level:		self.player_level,
	speeds:				self.npc_chaser_speeds,
	count_chasers:		self.npc_count_chasers,
	difficulty:			self.npc_difficulty,
	sprites:			self.npc_chaser_sprites,
	aggro_dist:			self.npc_aggro_dist,
	path_prob:			self.npc_path_prob,
	move_func:			self.npc_move_func,
	path_func:			self.npc_path_func,
	moveable:			self.npc_moveable,
	instance_layer:		self.npc_instance_layer,
	game_control_obj:	obj_game_classic,
	target:				self.npc_target_obj
};

var instances_chasers = array_create(self.npc_count_chasers);
for (var i = 0; i < self.npc_count_chasers; i++){
	instances_chasers[i] = setup_npc_chaser_classic(self.npc_struct);
}

self.env = {
	maze:		setup_maze(self.maze_struct.gate_pos, 
	                       self.maze_struct.pos_vert, 
						   self.maze_struct.pos_horz, 
						   self.maze_struct.instance_layer),
	npc:		instances_chasers,
	timer:		setup_timer_classic(self.timer_struct),
	banner:		setup_trackers_classic(self.tracker_struct),
	veggies:	array_create(self.harvest_veggie_count),
	veggie:		noone
}


self.pc_struct = {
	env:					self.env,
	difficulty:				self.difficulty,
	rail_curve:				self.rail_curve,
	pos:					self.player_pos,
	player_speed:			self.player_speed,
	player_sprite:			self.player_sprite,
	offset_wall:			self.wall_offset_sprite,
	player_multipliers:		self.player_multipliers,
	objective_func:			self.player_obj_func,
	npc_interact_func:		self.player_npc_func,
	veg_interact_func:		self.player_veg_func,
	item_interact_func:		self.player_item_func,
	player_move_func:		self.player_move_func,
	player_action_funcs:	self.player_action_funcs,
	game_control_obj:		obj_game_classic,
	gate_pop_pos:			self.gate_pop_pos,
	gate_pop_dir:			self.gate_pop_dir,
	gate_move_func:			self.gate_move_func,
	item_count_func:		self.player_item_count_func,
	instance_layer:			self.player_instance_layer
};


self.pc_options = {
	env:				self.pc_struct.env,
	rail_curve:			self.pc_struct.rail_curve,	
	player_speed:		self.pc_struct.player_speed,
	sprite_index:		self.pc_struct.player_sprite,
	offset_wall:		self.pc_struct.offset_wall,
	count_items:		self.pc_struct.item_count_func(self.pc_struct.difficulty),
	player_lives:		4 -	self.pc_struct.difficulty,
	player_multipliers:	self.pc_struct.player_multipliers,
	game_control_obj:	self.pc_struct.game_control_obj,
	objective_func:		self.pc_struct.objective_func,
	npc_interact_func:	self.pc_struct.npc_interact_func,
	veg_interact_func:	self.pc_struct.veg_interact_func,
	item_interact_func:	self.pc_struct.item_interact_func,
	move_func:			self.pc_struct.player_move_func,
	actions_func:		self.pc_struct.player_action_funcs
};

for (var i = 0; i < self.player_count; i++){
	var instances_items = setup_items_classic(self.items_struct);
	
	self.players[i] = {level:  1,
					   player: instance_generate_grid(obj_player,
					                                  self.pc_struct.pos, 
													  global.offset_sprite,
													  global.grid_origin_x,
													  global.grid_origin_y,
					                                  self.pc_struct.instance_layer, 
													  self.pc_options),
					   gates:  setup_walls_gate_flaps_classic(self.pc_struct),
					   aphids: instances_items.aphids,
					   items:  instances_items.items};
					   
	if (i == 1){
		instances_operate_struct(self.players[i], instance_deactivate_object);
	}
}

instance_activate_object(obj_game_classic);

global.maze_grid = maze_build_grid(self.maze_struct);
self.env.timer[self.timer_index].image_speed = (self.player_level) * self.timer_speed_multiplier;
self.alarm[3] = game_get_speed(gamespeed_fps) * self.multiplier_change_speed[self.player_level];
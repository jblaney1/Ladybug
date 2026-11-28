global.debounce_time = 0.2;
global.maze_grid = {};

// Banner Information
self.banner_box_colors = [[self.banner_color_harvest , self.banner_color_extra     , self.banner_color_multiplier],
						  [self.banner_color_top_left, self.banner_color_top_middle, self.banner_color_top_right],
						  [self.banner_color_bot_left, self.banner_color_bot_middle, self.banner_color_bot_right]
];

// Player Information
self.players       = array_create(self.player_count);
self.player_scores = array_create(self.player_count, 0);
self.player_deaths = array_create(self.player_count, 0);

self.banner_offsets_x = array_create(self.banner_sections,0);
self.banner_offsets_y = [
	0,
	self.banner_height + 2*self.banner_separator_y + self.maze_height,
	2*self.banner_height + 3*self.banner_separator_y + self.maze_height
];

var section_width = (self.banner_width / self.banner_sections) - (self.banner_sections - 1) * self.banner_separator_x
for (var i = 0; i < self.banner_sections; i++){
	self.banner_offsets_x[i] = (section_width + self.banner_separator_x) * i;
}

var wall_width = sprite_get_width(sprite_wall_classic);
var wall_height = sprite_get_height(sprite_wall_classic);

var offset_width = sprite_get_width(self.player_sprite) / 2;
var offset_height = sprite_get_height(self.player_sprite) / 2;

self.items_struct = {
	rows:				self.maze_rows,
	cols:				self.maze_cols,
	origin_x:			self.maze_origin_x + wall_width,
	origin_y:			self.maze_origin_y + wall_height,
	difficulty:			self.difficulty,
	offset_sprite:		self.offset_sprite,
	powerup_count:		self.powerup_count,
	reserved_positions: [self.npc_chaser_position, self.player_position, 104, 115],
	veggie_sprites:		self.veggie_sprites,
	veggie_image_alpha: 1
};

self.npc_struct = {
	rows:				self.maze_rows,
	cols:				self.maze_cols,
	origin_x:			self.maze_origin_x + wall_width + offset_width,
	origin_y:			self.maze_origin_y + wall_height + offset_height,
	position:			self.npc_chaser_position,
	player_level:		self.player_level,
	npc_chaser_speeds:	self.npc_chaser_speeds,
	count_chasers:		self.npc_count_chasers,
	difficulty:			self.npc_difficulty,
	npc_chaser_sprites:	self.npc_chaser_sprites,
	offset_sprite:		self.offset_sprite,
	aggro_dist:			self.npc_aggro_dist,
	path_prob:			self.npc_path_prob,
	move_func:			self.npc_move_func,
	path_func:			self.npc_path_func,
	moveable:			self.npc_moveable,
	game_control_obj:	obj_game_classic
};

self.maze_struct = {
	populator_h:			self.maze_pop_h,
	populator_v:			self.maze_pop_v,
	populator_g:			self.maze_pop_g,
	populator_g_spin:		self.maze_pop_spin,
	rows:					self.maze_rows,
	cols:					self.maze_cols,
	origin_x:				self.maze_origin_x,
	origin_y:				self.maze_origin_y,
	boarder_width:			self.maze_b_width,
	boarder_height:			self.maze_b_height,
	boarder_offset_top:		self.maze_offset_b_top,
	boarder_offset_bot:		self.maze_offset_b_bot,
	boarder_offset_right:	self.maze_offset_b_right,
	boarder_offset_left:	self.maze_offset_b_left,
	grid_offset:			self.maze_grid_offset,
	grid_origin_x:			self.maze_grid_origin_x,
	grid_origin_y:			self.maze_grid_origin_y,
	grid_act_eval_func:		self.maze_grid_act_func,
	grid_count_act:			self.maze_grid_count_act,
	offset_sprite:			self.offset_sprite,
	gate_move_func:			self.gate_move_func,
	gate_origin_x:			self.maze_origin_x + sprite_get_width(sprite_gate_pin) / 2,
	gate_origin_y:			self.maze_origin_y + self.offset_sprite + sprite_get_height(sprite_gate_pin) / 2,
	count_actions:			0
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

var instances_chasers = array_create(self.npc_count_chasers);
for (var i = 0; i < self.npc_count_chasers; i++){
	instances_chasers[i] = setup_npc_chaser(self.npc_struct);
}

self.env = {
	maze:		setup_maze_classic(self.maze_struct),
	npc:		instances_chasers,
	timer:		setup_timer(timer_struct),
	banner:		setup_trackers_classic(self.tracker_struct),
	veggies:	array_create(self.harvest_veggie_count)
}

self.pc_struct = {
	env:					self.env,
	rows:					self.maze_rows,
	cols:					self.maze_cols,
	origin_x:				self.maze_origin_x + wall_width + offset_width,
	origin_y:				self.maze_origin_y + wall_height + offset_height,
	difficulty:				self.difficulty,
	rail_curve:				self.rail_curve,
	position:				self.player_position,
	player_speed:			self.player_speed,
	player_sprite:			self.player_sprite,
	offset_wall:			self.wall_offset_sprite,
	offset_sprite:			self.offset_sprite,
	player_multipliers:		self.player_multipliers,
	objective_func:			self.player_obj_func,
	npc_interact_func:		self.player_npc_func,
	veg_interact_func:		self.player_veg_func,
	item_interact_func:		self.player_item_func,
	player_move_func:		self.player_move_func,
	player_action_funcs:	self.player_action_funcs,
	game_control_obj:		obj_game_classic
};

for (var i = 0; i < self.player_count; i++){
	var instances_items = setup_items_classic(self.items_struct);
	
	self.players[i] = {level:  1,
					   player: setup_player(self.pc_struct),
					   gates:  setup_walls_gate_flaps(self.maze_struct),
					   aphids: instances_items.aphids,
					   items:  instances_items.items};
					   
	if (i == 1){
		instances_deactivate_struct(self.players[i]);
	}
}

instance_activate_object(obj_game_classic);

global.maze_grid = maze_build_grid(self.maze_struct);
self.env.timer[self.timer_index].image_speed = (self.player_level) * self.timer_speed_multiplier;
self.alarm[3] = game_get_speed(gamespeed_fps) * self.multiplier_change_speed[self.player_level];
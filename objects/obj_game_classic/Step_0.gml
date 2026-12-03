if (!self.waiting){
	if (InputCheck(INPUT_VERB.PAUSE) || self.unpause){
		self.waiting = true;
		
		if (self.unpause) { self.unpause = false; }
		
		if (self.is_paused){
			self.is_paused = false;
			instance_destroy(obj_menu_game);
			instances_operate_struct(self.players[self.player_index], instance_activate_object);
			self.alarm[2] = 1;
		}
		else{
			self.is_paused = true;
			instances_operate_struct(self.players[self.player_index], instance_deactivate_object);
			instance_activate_object(obj_game_classic);
			
			instance_create_layer(room_width/2,
			                      room_height/2,
								  "Instances_game",
								  obj_menu_game,
								  {game_control_obj: obj_game_classic,
								   menu:             global.classic_menu,
								   keys:             global.classic_keys});
		}
		
		self.alarm[11] = game_get_speed(gamespeed_fps) * global.debounce_time;
	}
}
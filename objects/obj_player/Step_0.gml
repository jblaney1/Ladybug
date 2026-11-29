if (self.moveable && !self.game_control_obj.is_paused){
	self.func_move(self.player_speed, self.collision_check_count);
	
	for (var i = 0; i < array_length(self.func_actions); i++){
		self.func_actions[i]();
	}
}
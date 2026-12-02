if (self.moveable && !self.game_control_obj.is_paused){
	self.move_func(self.player_speed, self.collision_check_count);
	
	var len =  array_length(self.actions_func);
	for (var i = 0; i < len; i++){
		self.actions_func[i]();
	}
}
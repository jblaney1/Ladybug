if (self.moveable && !self.game_control_obj.is_paused){
	self.func_move();
	
	for (var i = 0; i < array_length(self.func_actions); i++){
		self.func_actions[i]();
	}
}
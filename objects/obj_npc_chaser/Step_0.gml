if (!self.game_control_obj.is_paused && self.moveable && !self.stuck){
	self.func_move(self.path, 
	               self.func_path, 
				   self.npc_speed,
				   self.step_size,
				   self.collision_check_count);
}
if (!self.game_control_obj.is_paused && self.moveable){
	self.move_func(self.path, 
		           self.path_func, 
				   self.npc_speed,
				   self.step_size,
				   self.collision_check_count);
}
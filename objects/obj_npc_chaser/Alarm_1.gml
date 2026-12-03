// Restart movement after player veggie interaction

if (x != self.start_x && y != self.start_y && !self.game_control_obj.is_paused){
	self.moveable = true;
}
else if (self.game_control_obj.is_paused){
	self.alarm[1] = game_get_speed(gamespeed_fps) * self.game_control_obj.npc_veggie_delay;
}
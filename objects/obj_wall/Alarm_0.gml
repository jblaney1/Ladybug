if (self.moveable){
	self.moveable = false;
	self.move_func();
	self.alarm[1] = game_get_speed(gamespeed_fps) * global.debounce_time;
}
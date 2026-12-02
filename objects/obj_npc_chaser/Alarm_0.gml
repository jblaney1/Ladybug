// Stuck?

if (!self.game_control_obj.is_paused && self.moveable){
	if (self.prev[0] == x && self.prev[1] == y){
		npc_unstick();
	}
	else{
		self.prev = [x, y];
	}
}

self.alarm[0] = game_get_speed(gamespeed_fps) / self.npc_speed;
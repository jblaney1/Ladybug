// Multiplier Change Events
if (!self.is_paused){
	self.score_multiplier_index = (self.score_multiplier_index + 1 < array_length(self.score_multipliers)) ? self.score_multiplier_index + 1 : 0;
	self.score_multiplier = self.score_multipliers[self.score_multiplier_index];

	for (var i = 0; i < self.powerup_count; i++) {
		if (instance_exists(self.players[self.player_index].items[i])){
			self.players[self.player_index].items[i].image_index = self.item_sprite_index[self.score_multiplier_index];
		}
	}

	self.alarm[3] = game_get_speed(gamespeed_fps) * self.multiplier_change_speed[self.score_multiplier_index];
}
/*
* Level Completion Events
*
*
*/


if (self.players[self.player_index].player.harvest){
	if (self.harvest_timer == self.harvest_collect_delay){
		self.harvest_timer--;
		self.harvest_veggies = setup_event_harvest_classic(self.harvest_veggie_start,
		                                                   self.veggie_sprites,
														   self.players[self.player_index], 
														   self.env, 
														   self.pc_struct);
	}
	else if (array_length(self.harvest_veggies) < self.harvest_veggie_count){
		self.harvest_veggies = array_concat(self.harvest_veggies, [generate_random_veggie(self.items_struct)]);
	}
	else if (self.harvest_timer > 0){
		self.harvest_timer--;
	}
	else{
		instances_operate_array(self.harvest_veggies, instance_destroy);
		self.harvest_timer = self.harvest_collect_delay;
		self.players[self.player_index].player.harvest = false;
	}

	self.alarm[1] = game_get_speed(gamespeed_fps) * self.harvest_timer_delay;
}
else{
	self.player_level += 1;
	self.npc_struct.player_level = self.player_level;
	self.players[self.player_index].level = self.player_level;

	player_level_up_classic_helper(self.players[self.player_index], 
							       self.pc_struct, 
								   self.items_struct, 
								   self.maze_struct);

	maze_reset_classic(self, self.players[self.player_index].player);
}
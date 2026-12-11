// Boarder Timer Events
if (!self.is_paused){
	if (self.current_timer == array_length(self.env.timer)-1) {
		self.current_timer = 0;
		timer_reset(self.env.timer);
	
		var count = 0;
		while (count < self.npc_count_chasers && self.env.npc[self.npc_chaser_index].moveable){
			count++;
			self.npc_chaser_index = (self.npc_chaser_index + 1) % self.npc_count_chasers;
		}
		
		count++;
		if (!self.env.npc[self.npc_chaser_index].moveable){
			self.env.npc[self.npc_chaser_index].moveable = true;
			
			if (count >= self.npc_count_chasers - 1){
				if (!instance_exists(self.env.veggie)){
					self.env.veggie = setup_items_veggie(self.items_struct.veggie_sprites[self.player_level%self.items_struct.veggie_sprite_count],
					                                     self.items_struct.reserved_pos[0],
														 self.items_struct.veggie_image_alpha,
														 self.items_struct.instance_layer);
				}
			}
			else {
				if(instance_exists(self.env.veggie)){
					instance_destroy(self.env.veggie);
				}
			}	
		}
	}
	else{
		self.current_timer += 1;
	}

	self.env.timer[self.current_timer].image_speed = (self.player_level + 1) * self.timer_speed_multiplier;
}
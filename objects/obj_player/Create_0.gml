self.start_x = x;
self.start_y = y;

self.player_multiplier_index = 0;

self.player_harvest = array_create(7, 0);
self.player_extra = array_create(5, 0);

self.sprite_offset_x = self.sprite_width / 2;
self.sprite_offset_y = self.sprite_height / 2;

self.step_size = self.player_speed / self.collision_check_count;
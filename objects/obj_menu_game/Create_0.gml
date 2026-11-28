self.waiting = false;
self.top_menu_index = 0;
self.sub_menu_index = 0;
self.action_taken = false;
self.options  = self.menu[$ self.keys[0]][1];
self.debounce_time = game_get_speed(gamespeed_fps) * global.debounce_time;
self.sections = compute_offset_sections(array_length(self.keys), room_width, 16);
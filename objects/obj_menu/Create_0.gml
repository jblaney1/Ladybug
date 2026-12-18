self.waiting = false;
self.opt_index = 0;
self.action_taken = false;
self.menu_stack = [];
self.debounce_time = game_get_speed(gamespeed_fps) * global.debounce_time;
self.start_x = x;
self.start_y = y;

self.alarm[0] = 1;
self.stuck = false;
self.path = array_create(0);
self.prev = array_create(2,0);
self.path_prob_count = array_length(self.follow_path_prob)-1;
self.step_size = self.npc_speed / self.collision_check_count;

self.step_count = 0;
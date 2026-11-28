// Stuck?

if (!self.game_control_obj.is_paused && self.moveable){
	if (self.prev[0] == x && self.prev[1] == y){
		self.stuck = true;
		var x_index = convert_xy_to_row_col(x, global.maze_grid.cols, global.maze_grid.offs);
		var y_index = convert_xy_to_row_col(y, global.maze_grid.rows, global.maze_grid.offs);
		x = global.maze_grid.cols[x_index];
		y = global.maze_grid.rows[y_index];
		self.func_path(100);
	}
	else{
		self.stuck = false;
		self.prev = [x, y];
	}
}

self.alarm[0] = game_get_speed(gamespeed_fps) * 1;
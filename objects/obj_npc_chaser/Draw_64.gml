if (global.debug){
	
	var len = array_length(self.path);

	if (len > 1){
		for (var i = 0; i < len; i++){
			draw_text(self.path[i][0], self.path[i][1], "+");
		}
	
		var index = 0;
		for (var i = 0; i < global.rows; i++){
			index = i * global.cols;
			for (var j = 0; j < global.cols; j++){
				draw_text(global.maze_grid.cols[j], global.maze_grid.rows[i], self.temp[index + j]);	
			}
		}
	}
}
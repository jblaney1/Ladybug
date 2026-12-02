
var len = array_length(self.path);

if (len > 1000){
	for (var i = 0; i < len; i++){
		draw_text(self.path[i][0], self.path[i][1], "+");
	}
	
	var cols = array_length(global.maze_grid.cols);
	for (var i = 0; i < array_length(global.maze_grid.rows); i++){
		for (var j = 0; j < cols; j++){
			draw_text(global.maze_grid.cols[j], global.maze_grid.rows[i], self.temp[i*cols + j]);	
		}
	}
}
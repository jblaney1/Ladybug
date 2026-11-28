var len = array_length(self.path);

if (len > 0){
	if self.stuck { draw_text(x, y, [x, y]); }
	for (var i = 0; i < len; i++){
		draw_text(self.path[i][0], self.path[i][1], "+");
	}
}
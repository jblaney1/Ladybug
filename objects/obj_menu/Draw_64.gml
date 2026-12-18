// Blank Screen
draw_rectangle_colour(
	0,
	0,
	room_width, 
	room_height, 
	self.colors_background[0], 
	self.colors_background[1], 
	self.colors_background[2], 
	self.colors_background[3], 
	false
);

var len = array_length(self.menu.items);
var offset_x = room_width / 2;
var offset_y = room_height / 2 - len * self.opt_offset;
var offset_y_val = room_height / 2 + len * self.opt_offset;

draw_text(
	offset_x,
	offset_y - 2*self.opt_offset,
	self.menu.title
);

for (var i = 0; i < len; i++){
	if (i == self.opt_index){
		
		draw_text(
			offset_x,
			offset_y_val,
			self.menu.items[i].value
		);
		
		draw_text(
			offset_x,
			offset_y_val - self.opt_offset,
			self.menu.items[i].help
		);
		menu_highlight_option();
	}
	draw_text(
		offset_x, 
		offset_y + self.opt_offset*i, 
		self.menu.items[i].title
	);
	menu_highlight_reset();
}

draw_text(
	offset_x,
	room_height - 4 * self.opt_offset,
	global.gui_controls_text
);
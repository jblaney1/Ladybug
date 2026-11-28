// Blank Screen
draw_rectangle_colour(0,
					  0,
					  room_width, 
					  room_height, 
					  self.colors_background[0], 
					  self.colors_background[1], 
					  self.colors_background[2], 
					  self.colors_background[3], 
					  false);

// Top Menu Banner
var offset_y_prop = self.origin_y;
draw_rectangle_colour(0, 
					  self.origin_y, 
					  room_width, 
					  offset_y_prop + self.offset_y,
					  self.colors_top_menu[0],
					  self.colors_top_menu[1],
					  self.colors_top_menu[2],
					  self.colors_top_menu[3],
					  false);


// Banner Spacer
offset_y_prop += self.offset_y;
draw_rectangle_colour(0, 
					  offset_y_prop, 
					  room_width, 
					  offset_y_prop + self.offset_spacer,
					  self.colors_separator[0],
					  self.colors_separator[1],
					  self.colors_separator[2],
					  self.colors_separator[3],
					  false);

// Sub-Menu Banner
offset_y_prop += self.offset_spacer;
draw_rectangle_colour(0, 
					  offset_y_prop, 
					  room_width, 
					  offset_y_prop + 8*self.offset_y,
					  self.colors_sub_menu[0],
					  self.colors_sub_menu[1],
					  self.colors_sub_menu[2],
					  self.colors_sub_menu[3],
					  false);

var len = array_length(self.keys)
for (var i = 0; i < len; i++){
	if (i == self.top_menu_index){ 
		menu_highlight_option(); 
		self.options = self.menu[$ self.keys[i]];
	}
	else { menu_highlight_reset(); }
	
	draw_text(self.sections[i], 
			  self.origin_y, 
			  self.keys[i]
			  );
}

len = array_length(self.options);
for (var i = 0; i < len; i++){
	if (i == self.sub_menu_index){ 
		menu_highlight_option();
	}
	else { menu_highlight_reset(); }
	
	draw_text(self.origin_x, 
			  self.origin_y + (i * self.offset_y + 2 * self.offset_y), 
			  self.options[i][0]
			  );
}
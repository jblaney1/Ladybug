if (!self.is_paused){
	gui_draw_banner_boxes_classic(
		self.banner_offsets_x[0],
		self.banner_offsets_y[0],
		self.banner_width,
		self.banner_height,
		self.banner_sections,
		self.banner_separator_x,
		self.banner_bot_colors[0]
	);

	gui_draw_banner_boxes_classic(
		self.banner_offsets_x[0],
		self.banner_offsets_y[1],
		self.banner_width,
		self.banner_height,
		self.banner_sections,
		self.banner_separator_x,
		self.banner_bot_colors[1]
	);

	// Draw Player Information
	var width = sprite_get_width(self.player_sprite);
	var origin_x = self.banner_offsets_x[0] + 2*self.banner_separator_x;
	var origin_y = self.banner_offsets_y[0] + 4*self.banner_separator_y;
	
	for (var i = 0; i < self.players[self.player_index].player.player_lives; i++){		
		draw_sprite_ext(
			self.player_sprite, 
			-1,	
			origin_x, 
			origin_y, 
			self.banner_player_scale, 
			self.banner_player_scale, 
			0, 
			c_white, 
			1
		);
		
		origin_x += width;
	}

	draw_text(
		self.banner_offsets_x[1] + self.banner_text_offset_x, 
		self.banner_offsets_y[0] + self.banner_text_offset_y, 
		"Player: " + string(self.player_index + 1)
	);
	
	draw_text(
		self.banner_offsets_x[2] + self.banner_text_offset_x, 
		self.banner_offsets_y[0] + self.banner_text_offset_y, 
		"Score: " + string(self.players[self.player_index].player.player_score)
	);

	// Draw Level Information
	self.veggie_value = self.veggie_value_base * self.player_level;
	self.veggies_sprite_index = (self.player_level - 1) % array_length(self.veggie_sprites);

	var veggie_sprite = self.veggie_sprites[self.veggies_sprite_index];
	draw_sprite_ext(veggie_sprite,
					-1,
					self.banner_offsets_x[0] + sprite_get_width(veggie_sprite) / 2,
					self.banner_offsets_y[1] + sprite_get_height(veggie_sprite) / 2,
					self.banner_veggie_scale,
					self.banner_veggie_scale,
					0,
					c_white,
					1);
					
	draw_text(
		self.banner_offsets_x[0] + self.banner_text_offset_x, 
		self.banner_offsets_y[1] + self.banner_text_offset_y, 
		"Value: " + string(self.veggie_value)
	);
	
	draw_text(
		self.banner_offsets_x[1] + self.banner_text_offset_x, 
		self.banner_offsets_y[1] + self.banner_text_offset_y, 
		"Level: " + string(self.player_level)
	);
	
	draw_text(
		self.banner_offsets_x[2] + self.banner_text_offset_x, 
		self.banner_offsets_y[1] + self.banner_text_offset_y, 
		"High Score: " + string(self.high_score)
	);
}


if (global.debug){
	if (array_length(global.maze_grid.dirs) > 0){
		var col = convert_xy_to_row_col(obj_player.x, global.maze_grid.cols, global.offset_sprite/2);
		var row = convert_xy_to_row_col(obj_player.y, global.maze_grid.rows, global.offset_sprite/2);
		
		draw_text(
			obj_player.x, 
			obj_player.y, 
			global.maze_grid.dirs[row*global.cols+col]
		);
	}
}
if (!self.waiting){
	if (InputCheck(INPUT_VERB.RIGHT)){
		self.action_taken = true;
		self.sub_menu_index = 0;
		self.top_menu_index = (self.top_menu_index + 1 < array_length(self.keys)) ? self.top_menu_index + 1 : 0;
	}

	if (InputCheck(INPUT_VERB.LEFT)){
		self.action_taken = true;
		self.sub_menu_index = 0;
		self.top_menu_index = (self.top_menu_index > 0) ? self.top_menu_index - 1 : array_length(self.keys) - 1;	
	}

	if (InputCheck(INPUT_VERB.UP)){
		self.action_taken = true;
		var sub_menu_options = self.menu[$ self.keys[self.top_menu_index]];
		self.sub_menu_index = (self.sub_menu_index > 0) ? self.sub_menu_index - 1 : array_length(sub_menu_options) - 1;	
	}

	if (InputCheck(INPUT_VERB.DOWN)){
		self.action_taken = true;
		var sub_menu_options = self.menu[$ self.keys[self.top_menu_index]];
		self.sub_menu_index = (self.sub_menu_index + 1 < array_length(sub_menu_options)) ? self.sub_menu_index + 1 : 0;
	}

	if (InputCheck(INPUT_VERB.SELECT)){
		self.action_taken = true;
		self.menu[$ self.keys[self.top_menu_index]][self.sub_menu_index][1]();
	}
	
	if (self.action_taken){
		self.waiting = true;
		self.alarm[11] = self.debounce_time;
	}
}
else{
	self.action_taken = false;
}
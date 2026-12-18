if (!self.waiting){
	if (InputCheck(INPUT_VERB.UP)){
		self.action_taken = true;
		self.opt_index = (self.opt_index > 0) ? self.opt_index - 1 : array_length(self.menu.items);
	}

	if (InputCheck(INPUT_VERB.DOWN)){
		self.action_taken = true;
		self.opt_index = (self.opt_index < array_length(self.menu.items)-1) ? self.opt_index + 1 : 0;
	}
	
	if (InputCheck(INPUT_VERB.LEFT)){
		self.action_taken = true;
		if (self.menu.items[self.opt_index].type == "action"){
			self.menu.items[self.opt_index](-1);
		}
	}
	
	if (InputCheck(INPUT_VERB.RIGHT)){
		self.action_taken = true;
		if (self.menu.items[self.opt_index].type == "action"){
			var len = array_length(self.menu.items[self.opt_index].options);
			self.act_index = (self.act_index);
			self.menu.items[self.opt_index](1);
		}
	}

	if (InputCheck(INPUT_VERB.SELECT)){
		self.action_taken = true;
		self.menu.items[self.opt_index].action(self.menu.items,);
	}
	
	if (InputCheck(INPUT_VERB.CANCEL)){
		self.action_taken = true;
		if (array_length(self.menu_stack) > 0){
			var parent = array_last(self.menu_stack);
			self.menu = parent.menu;
			self.opt_index = parent.index;
			menu_operate_stack(array_pop, self.menu_stack);
		}
	}
	
	if (self.action_taken){
		self.waiting = true;
		self.alarm[11] = self.debounce_time;
	}
}
else{
	self.action_taken = false;
}
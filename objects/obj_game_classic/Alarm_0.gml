/* 
* Player Death Events
* 
* When a player dies, remove active player from the maze and
* put the next player in the maze. If the player is out of 
* lives let them know, store their score, and check for game 
* over condition. 
*/

// If the player is out of lives, end their game
// Otherwise just deactivate their game
player_reset_classic(self.players[self.player_index].player, self.pc_struct);
self.player_deaths[self.player_index] = player_eval_game_over_classic(self.players[self.player_index].player);
self.player_scores[self.player_index] = self.players[self.player_index].player.player_score;
instances_operate_struct(self.players[self.player_index], instance_deactivate_object);

var count_dead_players = array_sum(self.player_deaths);

// Remove player from the maze and continue gameplay
if (count_dead_players < self.player_count){

	self.player_index = (self.player_index + 1) % self.player_count;

	instance_activate_object(obj_game_classic);

	instances_operate_struct(self.players[self.player_index], instance_activate_object);
	
	self.player_level = self.players[self.player_index].level;
	self.npc_struct.player_level = self.player_level;
	maze_reset_classic(self, self.players[self.player_index].player);
}
// Save highscores and offer to reset the game
else{ 
	// Play again
	delete self.pc_struct;
	delete self.npc_struct;
	delete self.maze_struct;
	delete self.items_struct;

	instances_operate_struct(self.players, instance_destroy);
	instance_destroy(self.maze);
	
	// Return to Main Menu
}
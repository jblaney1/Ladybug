/* Player Death
* Remove active player from the maze.
* If the player is out of lives let them know, store their score, and check for game over condition 
* Else Reset the npc chasers, timer, and multipliers
* Set the items and banner for the new active player
*/

// If the player is out of lives, end their game
// Otherwise just deactivate their game
if(instance_exists(self.veggie)){
	instance_destroy(self.veggie);
}
				
player_reset_classic(self.players[self.player_index].player, self.pc_struct);

self.player_deaths[self.player_index] = player_eval_game_over_classic(self.players[self.player_index].player);
self.player_scores[self.player_index] = self.players[self.player_index].player.player_score;
instances_deactivate_struct(self.players[self.player_index]);

var count_dead_players = array_sum(self.player_deaths);

if (count_dead_players < self.player_count){

	self.player_index = (self.player_index + 1) % self.player_count;

	instance_activate_object(obj_game_classic);

	instances_activate_struct(self.players[self.player_index]);
	
	self.player_level = self.players[self.player_index].level;
	self.npc_struct.player_level = self.player_level;
	maze_reset_classic(self.players[self.player_index].player);
}
else{
	// Play again
	delete self.pc_struct;
	delete self.npc_struct;
	delete self.maze_struct;
	delete self.items_struct;

	for (var i = 0; i < self.player_count; i++){
		player_destroy(self.players[i]);
	}

	instance_destroy(self.maze);
	
	// Return to Main Menu
}
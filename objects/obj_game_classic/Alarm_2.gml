/*
* Boarder Timer Events
*
* Only run the boarder events when the game is unpaused.
* 
*/


if (!self.is_paused){
	self.boarder_event_func();
}
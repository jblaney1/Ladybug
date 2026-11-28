if (other.sprite_index == sprite_skull){
	instance_destroy(other);
	self.moveable = false;
	npc_reset();
}
/*
* Author: Josh Blaney
* Year: 2026
* 
* Description:
*
*
* Functions:
* - file_operation(filename, struct, operation)
* - resolution_change(width, height)
*
* Dependencies
*
*/

/**
* Attempts to perform the provided operation on the file found at the filename provided.
* 
* @arg {string} filename | The name of the file to read from
* @arg {struct} struct   | the structure to store the data in
*/
function file_operation(filename, struct, operation){
	ini_open(filename);
	var len = array_length(struct);
	var file_data;
	
	for (var i = 0; i < len; i++){
		if (typeof(struct[i].values) == "real"){
			file_data[i] = operation(struct[i].section, struct[i].key, struct[i].values);
		}
		else if (typeof(struct[i].values) == "string"){
			file_data[i] = operation(struct[i].section, struct[i].key, struct[i].values);
		}
	}
	
	ini_close();
	
	return file_data;
}


/**
* Changes the resolution of the game
* 
* @arg {int} width  | The new resolution width
* @arg {int} height | The new resolution height
*/
function resolution_change(width, height){
	window_set_size(width, height);
	surface_resize(application_surface, width, height);
	display_set_gui_size(width, height);
}
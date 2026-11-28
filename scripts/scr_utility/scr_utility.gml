/*
* Author: Josh Blaney
* Date: 11/24/2026
* 
* Description:
*
*
* Functions:
* - array_sum(input_array)
* - compute_offset_sections(section, width_total, origin=0)
* - 
*
* Dependencies
*
*/

/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function file_read(filename, struct){
	ini_open(filename);
	var len = array_length(struct);
	var file_data;
	
	for (var i = 0; i < len; i++){
		if (typeof(struct[i].values) == "real"){
			file_data[i] = ini_read_real(struct[i].section, struct[i].key, struct[i].values);
		}
		else if (typeof(struct[i].values) == "string"){
			file_data[i] = ini_read_string(struct[i].section, struct[i].key, struct[i].values);
		}
	}
	
	ini_close();
	
	return file_data;
}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function file_write(filename, struct){
	ini_open(filename);
	var len = array_length(struct);
	
	for (var i = 0; i < len; i++){
		if (typeof(struct[i].values) == "real"){
			ini_write_real(struct[i].section, struct[i].key, struct[i].values);
		}
		else if (typeof(struct[i].values) == "string"){
			ini_write_string(struct[i].section, struct[i].key, struct[i].values);
		}
	}
	
	ini_close();
}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function profile_read(filename, struct){
	
}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function profile_write(filename, struct){
	
}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function resolution_change(width, height){
	window_set_size(width, height);
	surface_resize(application_surface, width, height);
	display_set_gui_size(width, height);
}
/*
* Author: Josh Blaney
* Date: 11/28/2026
* 
* Description:
* A collection of functions that either do not neatly fit 
* into one script or are generally used by multiple scripts.
*
* Functions:
* - array_sum(input_array)
* - compute_offset_sections(section, width_total, origin=0)
* - convert_xy_to_row_col(xy, indices, offset=0)
* - convert_index_row_col(index, origin, offset)
* - distance_manhattan(arr1, arr2)
* - instances_activate_struct(struct)
* - instances_deactivate_struct(struct)
*
* Dependencies
*
*/



/**
* Iterates through the top level structure and searches each array that it contains for the provided value.
*
* @arg    {struct} struct | The structure of arrays to search
* @arg    {any   } value  | The value to search for
* @return {bool  }        | Was the value found?
*/
function array_search_SoA(struct, value){
	var len = array_length(struct);
	
	for (var i = 0; i < len; i++){
		if (array_contains(struct[i], value)) { return true; }
	}
	
	return false;
}


/**
* A standard array summation for numbers, real or int that takes an array of numbers as input and returns a single real value.
* 
* @arg    {array} array | An array of numbers
* @return {real }       | The sum of the elements in the array
*/
function array_sum(array){
	var sum = 0;
	var len = array_length(array);
	
	for (var i = 0; i < len; i++){
		sum += array[i];	
	}
	
	return sum;
}


/**
* Divides the provided width into equal length sections offset by origin. Returns an array of the starting points for each section.
*
* @arg    {int  } sections    | The number of sections to divide the width by
* @arg    {int  } width_total | The total number of pixels available to divide
* @arg    {int  } origin      | The starting point for the sections
* @return {array} offsets     | An array of the starting points for each section
*/
function compute_offset_sections(sections, width_total, origin=0){
	var offsets = array_create(sections, origin);
	var width = (width_total - origin) / sections;
	
	for (var i = 1; i < sections; i++){
		offsets[i] = offsets[i-1] + width;
	}
	
	return offsets;
}


/**
* Finds and returns the nearest rail to the provided xy position with the constraint that the rail be within the offset.
*
* @arg    {real } xy      | The x or y position to check
* @arg    {array} indices | The list of indicies to search
* @arg    {real } offset  | The offset between edges and rails
* @return {real }         | The x or y position of the nearest rail
*/
function convert_xy_to_rail(xy, indices, offset){
	var index = 0;
	var between = false;
	var len = array_length(indices) - 1;
	
	while(index < len){
		between = xy > indices[index]-offset && xy < indices[index]+offset;
		
		if (between || indices[index] == xy){
			break;
		}
		
		index++;
	}
	
	return indices[index];
}


/**
* Finds and returns the index of the row or column that is closest to the provided x or y value based on the values provided for the row and column indices and the provided row or column offset.
*
* @arg    {real } xy      | The x or y value to convert to row/col
* @arg    {array} indices | An array of the row or col positions
* @arg    {real } offset  | The offset between rows or cols
* @return {int  } index   | The index of the row/col that the xy value falls within
*/
function convert_xy_to_row_col(xy, indices, offset=0){
	var index = 0;
	var between = false;
	var len = array_length(indices) - 1;
	
	while(index < len){
		between = xy > indices[index]-offset && xy < indices[index]+offset;
		if (between || indices[index] == xy){
			break;
		}
		index++;
	}
	
	return index;
}


/**
* Computes the raw position of a row or col provided the origin, the index of the row or col, and the offset between rows or cols.
*
* @arg    {int } index  | The number of rows/cols to move
* @arg    {real} origin | The grids starting point for the rows or cols
* @arg    {real} offset | The distance between rows or cols
* @return {real}        | The raw coordinate of the index row or col.
*/
function convert_index_row_col(index, origin, offset){
	return origin + (index * offset);
}


/**
* Computes the distance between points as the sum of the absolute value of the difference between the coordinates along each individual axis. Much faster to compute that Euclidean distance.
*
* https://en.wikipedia.org/wiki/Taxicab_geometry
* 
* @arg    {array} arr1 | The coordinates of the first point
* @arg    {array} arr2 | The coordinates of the second point
* @return {real } sum  | The Manhattan distance between the points
*/
function distance_manhattan(arr1, arr2){
	var sum = 0;
	var len = array_length(arr1);
	
	for (var i = 0;  i < len; i++){
		sum += abs(arr1[i] - arr2[i]);
	}
	
	return sum;
}


/**
* Iterates through the keys in a struct and determines if the data associated with each key is an array of objects of an individual object and then attempts to activate all available objects.
*
* @arg {struct} struct | The struct of instances of activate
*/
function instances_activate_struct(struct){
	var keys = variable_struct_get_names(struct);
	var len_keys = array_length(keys);
	
	for (var i = 0; i < len_keys; i++){
		var values = struct[$ keys[i]];
		if (typeof(values) == "array"){
			var len_values = array_length(values);
			for (var j = 0; j < len_values; j++){
				instance_activate_object(values[j]);
			}
		}
		else{
			instance_activate_object(values);
		}
	}
}


/**
* Iterates through the keys in a struct and determines
* if the data associated with each key is an array of 
* objects of an individual object and then attempts to 
* deactivate all available objects.
* 
* @arg {struct} struct | The struct of instances to deactivate
*/
function instances_deactivate_struct(struct){
	var keys = variable_struct_get_names(struct);
	var len_keys = array_length(keys);
	
	for (var i = 0; i < len_keys; i++){
		var values = struct[$ keys[i]];
		if (typeof(values) == "array"){
			var len_values = array_length(values);
			for (var j = 0; j < len_values; j++){
				instance_deactivate_object(values[j]);
			}
		}
		else{
			instance_deactivate_object(values);
		}
	}
}
/*
* Author: Josh Blaney
* Date: 11/24/2026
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


/*
* array_sum(input_array)
* A standard array summation for numbers, real or int
* that takes an array of numbers as input and returns 
* a single real value.
* 
* inputs:
* - input_array (array): An array of numbers
* outputs:
* - sum (real): The sum of the elements in the array
*/
function array_sum(input_array){
	var sum = 0;
	var len = array_length(input_array);
	
	for (var i = 0; i < len; i++){
		sum += input_array[i];	
	}
	
	return sum;
}


/*
* compute_offset_sections(section, width_total, origin=0)
* Divides the provided width into equal length sections offset by origin.
* Returns an array of the starting points for each section.
*
* inputs:
* - sections    (int): The number of sections to divide the width by
* - width_total (int): The total number of pixels available to divide
* - origin      (int): The starting point for the sections
* outputs:
* - offsets (array): An array of the starting points for each section
*/
function compute_offset_sections(sections, width_total, origin=0){
	var offsets = array_create(sections, origin);
	var width = (width_total - origin) / sections;
	
	for (var i = 1; i < sections; i++){
		offsets[i] = offsets[i-1] + width;
	}
	
	return offsets;
}


/*
* convert_xy_to_row_col(xy, indices, offset=0)
* Finds and returns the index of the row or column that is
* closest to the provided x or y value based on the values
* provided for the row and column indices and the provided
* row or column offset.
*
* inputs:
* - xy      (real) : The x or y value to convert to row/col
* - indices (array): An array of the row or col positions
* - offset  (real) : The offset between rows or cols
* outputs:
* - index (int): The index of the row/col that the xy value falls within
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


/*
* convert_index_row_col(index, origin, offset)
* Computes the raw position of a row or col provided
* the origin, the index of the row or col, and the offset
* between rows or cols.
*
* inputs:
* - index  (int) : The number of rows/cols to move
* - origin (real): The grids starting point for the rows or cols
* - offset (real): The distance between rows or cols
* outputs:
* - (real): The raw coordinate of the index row or col.
*/
function convert_index_row_col(index, origin, offset){
	return origin + (index * offset);
}


/*
* distance_manhattan(arr1, arr2)
* Computes the distance between points as the 
* sum of the absolute value of the difference 
* between the coordinates along each individual 
* axis. Much faster to compute that Euclidean 
* distance.
*
* https://en.wikipedia.org/wiki/Taxicab_geometry
* 
* inputs:
* - arr1 (array): The coordinates of the first point
* - arr2 (array): The coordinates of the second point
* outputs:
* - sum (real): The Manhattan distance between the points
*/
function distance_manhattan(arr1, arr2){
	var sum = 0;
	var len = array_length(arr1);
	
	for (var i = 0;  i < len; i++){
		sum += abs(arr1[i] - arr2[i]);
	}
	
	return sum;
}


/*
* instances_activate_struct(struct)
* Iterates through the keys in a struct and determines
* if the data associated with each key is an array of 
* objects of an individual object and then attempts to 
* activate all available objects.
* 
* inputs:
* - struct (struct): The struct of instances of activate
* outputs:
* - 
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


/*
* instances_deactivate_struct(struct)
* Iterates through the keys in a struct and determines
* if the data associated with each key is an array of 
* objects of an individual object and then attempts to 
* deactivate all available objects.
* 
* inputs:
* - struct (struct): The struct of instances to deactivate
* outputs:
* - 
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
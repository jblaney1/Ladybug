/*
* Author: Josh Blaney
* Year: 2026
* 
* Description:
* A collection of functions that either do not neatly fit 
* into one script or are generally used by multiple scripts.
*
* Functions:
* - array_search_SoA_index(struct, value, index)
* - array_sum(input_array)
* - compute_offset_sections(section, width_total, origin=0)
* - convert_xy_to_row_col(xy, indices, offset=0)
* - convert_index_row_col(index, origin, offset)
* - distance_manhattan(arr1, arr2)
* - instance_generate(obj, pos, rows, cols, offset, origin_x, origin_y, instance_layer, options_struct={})
* - instances_operate_array(array, operation)
* - instances_operate_struct(struct, operation)
*
* Dependencies
*
*/



/**
* Iterates through the top level structure and searches each array that it contains for the provided value.
*
* @arg    {struct} struct | The structure of arrays to search
* @arg    {any   } value  | The value to search for
* @arg    {int   } index  | The index of the arrays to look for the value at
* @return {bool  }        | Was the value found?
*/
function array_search_SoA_index(struct, value, index){
	var len = array_length(struct);
	
	for (var i = 0; i < len; i++){
		if (struct[i][index] == value) { return true; }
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
* Check if a and b are equal according to == logic.
*
* @arg    {any } a | The first input
* @arg    {any } b | The second input
* @return {bool}   | If the two input are euqal
*/
function check_equal(a, b){
	return a == b;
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
* Converts a grid position to an x and y offset from the first grid position (top left)
*
* @arg    {int  } pos    | The position to convert
* @arg    {real } offset | The offset between grid positions
* @return {array}        | The x and y offsets from the first grid position
*/
function convert_pos_to_xy(pos, offset){
	var offset_x = (pos % global.rows) * offset;
	var offset_y = floor(pos / global.cols) * offset;
	
	return [offset_x, offset_y];
}


/**
* Finds and returns the nearest rail (grid column/row center position) to the provided xy position with the constraint that the rail be within the offset.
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
* Creates an instance of the provided object (obj) at the given position (pos_x, pos_y) on the specified instance layer (instance_layer) and with the provided optional properties (options). May create multiple instances at different positions if the positions are arrays instead of integers.
*
* @arg    {object        } obj            | The object to create an instance of
* @arg    {int,array     } pos_x          | The x position to create the instance at
* @arg    {int,array     } pos_y          | The y position to create the instance at
* @arg    {string        } instance_layer | The layer to create the instance in
* @arg    {struct        } options        | The options to create the instance with
* @return {instance,array}                | The instance(s) that were created
*/
function instance_generate(obj, pos_x, pos_y, instance_layer, options={}){
	
	if (typeof(pos_x) == "array"){
		var len = array_length(pos_x);
		var instances = array_create(len);
		
		for (var i = 0; i < len; i++){
			instance_create_layer(pos_x[i],
			                      pos_y[i],
								  instance_layer,
								  obj,
								  options);	
		}
		
		return instances;
	}
	else{
		return instance_create_layer(pos_x,
		                             pos_y,
									 instance_layer,
									 obj,
									 options);
	}	
}


/**
* Creates an instance (pos is an int) or an array of instances (pos is an array of ints) at the specified pos (pos) at the specified layer (instance_layer) with the speicified options (options_struct).
*
* @arg    {obj       } obj            | The object type to create
* @param  {int, array} pos            | The pos/pos's to create the instances at
* @arg    {real      } offset         | The offset to adjust positioning by when creating
* @arg    {real      } origin_x       | The origin of the playfield in the x dimension
* @arg    {real      } origin_y       | The origin of the playfield in the y dimension
* @arg    {string    } instance_layer | The instance layer to place the instance within
* @arg    {struct    } options_struct | The options to apply to the instances
* @return {obj, array} instances      | The instance/instance's that were created
*/
function instance_generate_grid(obj, pos, offset, origin_x, origin_y, instance_layer, options_struct={}){
	var offset_xy;
	
	if (typeof(pos) == "array"){
		var len = array_length(pos);
		var instances = array_create(len);
		for (var i = 0; i < len; i++){
			offset_xy = convert_pos_to_xy(pos[i], offset)
			instances[i] = instance_create_layer(origin_x + offset_xy[0],
			                                     origin_y + offset_xy[1],
												 instance_layer,
												 obj,
												 options_struct);
		}
		return instances
	}
	else{
		offset_xy = convert_pos_to_xy(pos, offset);
		return instance_create_layer(origin_x + offset_xy[0],
		                             origin_y + offset_xy[1],
									 instance_layer,
									 obj,
									 options_struct);
	}
}


/**
* Iterate through an array of instances and perform the specified operation on any instance that exists.
*
* @arg {array   } array     | The array of instances to operate on
* @arg {function} operation | The operation to be performed on the instances
*/
function instances_operate_array(array, operation){
	var len = array_length(array);
	
	for (var i = 0; i < len; i++){
		if (instance_exists(array[i])){
			operation(array[i]);
		}
	}
}


/**
* Iterates through the keys in a struct and determines if the data associated with each key is an array of objects or an individual object and then attempts to perform the operation on all available objects.
*
* @arg {struct  } struct    | The struct of instances to operate on
* @arg {function} operation | The operation to be performed on the instances
*/
function instances_operate_struct(struct, operation){
	var keys = variable_struct_get_names(struct);
	var len_keys = array_length(keys);
	
	for (var i = 0; i < len_keys; i++){
		var values = struct[$ keys[i]];
		if (typeof(values) == "array"){
			var len_values = array_length(values);
			for (var j = 0; j < len_values; j++){
				operation(values[j]);
			}
		}
		else{
			operation(values);
		}
	}
}
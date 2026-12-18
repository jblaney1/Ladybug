/*
* Author: Josh Blaney
* Year: 2026
* 
* Description:
* Defines both the colorscheme of the gui menus as well as the 
* functions called when gui interaction occurs.
*
* Functions:
* - 
*
* Dependencies
*
*/


/*
*	Define menu schemes
* Global menu items must have six elements, 
* title (string <any>)            |
* items (list   <struct>)         |
* help  (string <any>)            |
*/

global.gui_controls_text = "(up) and (down) to navigate options\n(enter) and (backspace) forward and backward\n(left) and (right) to change"

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

global.menu_audio	= {
	title : "AUDIO",
	type  : "menu",
	action: menu_action_change_menu,
	value : "",
	items : [
		{
			title : "Master Volume", 
			type  : "action",
			action: menu_master_volume_set,
			value : menu_master_volume_get(),
			items : menu_master_volume_get_options(),
			help  : "Changes the volume of the game as a whole"
		}, 
	    {
			title: "SFX Volume", 
			type  : "action",
			action: menu_sfx_volume_set,
			value : menu_sfx_volume_get(),
			items : menu_sfx_volume_get_options(),
			help: "Changes the volume of sound effects, running and powerups, only"
		},
		{
			title: "Dialogue Volume",
			type  : "action",
			action: menu_dialogue_volume_set,
			value : menu_dialogue_volume_get(),
			items : menu_dialogue_volume_get_options(),
			help: "Changes the volume of the dialogue only"
		},
		{
			title: "Music Volume", 
			type  : "action",
			action: menu_music_volume_set,
			value : menu_music_volume_get(),
			items : menu_music_volume_get_options(),
			help: "Changes the volume of the music only"
		}
	],
	help  : "Change Audio settings (Master, SFX, Dialogue, Music)"
};


global.menu_gameplay = {
	title : "GAMEPLAY",
	type  : "menu",
	action: menu_action_change_menu,
	value : "",
	items : [
		{
			title: "Key Bindings", 
			type  : "action",
			action: menu_key_bindings_set,
			value : menu_key_bindings_get(),
			items : menu_key_bindings_get_options(),
			help: ""
		}, 
	    {
			title: "Difficulty", 
			type  : "action",
			action: menu_difficulty_set,
			value : menu_difficulty_get(),
			items : menu_difficulty_get_options(),
			help: ""
		}
	],
	help  : ""
};

						   
global.menu_exit		= {
	title : "EXIT",
	type  : "menu",
	action: menu_action_change_menu,
	value : "",
	items : [
		{
			title: "Resume Game", 
			type  : "action",
			action: menu_game_resume,
			value : "",
			items : [],
			help: ""
		},
	    {
			title: "Save Game", 
			type  : "action",
			action: menu_game_save,
			value : "",
			items : [],
			help: ""
		},
		{
			title: "Return to Main Menu",
			type  : "action", 
			action: menu_return_to_main_menu(),
			value : "",
			items : [],
			help: ""
		}
	],
	help  : ""
};


global.menu_video	= {
	title : "VIDEO",
	type  : "menu",
	action: menu_action_change_menu,
	value : "",
	items : [
		{
			title : "Resolution", 
			type  : "action",
			action: menu_resolution_set,
			value : menu_resolution_get(),
			items : menu_resolution_get_options(),
			help  : ""
		},
	    {
			title : "Refresh Rate", 
			type  : "action",
			action: menu_refresh_rate_set,
			value : menu_refresh_rate_get(),
			items : menu_refresh_rate_get_options(),
			help: ""
		},
		{
			title : "Vsync", 
			type  : "action",
			action: menu_vsync_set,
			value : menu_vsync_get(),
			items : menu_vsync_get_options(),
			help: ""
		}
	],
	help  : ""
};


global.menu_main = {
	title : "MAIN MENU",
	type  : "menu",
	action: menu_action_change_menu,
	value : "",
	items : [
		
	],
	help  : ""
};


global.menu_pause = {
	title : "PAUSE MENU",
	type  : "menu",
	action: menu_action_change_menu,
	value : "",
	items : [
		global.menu_audio,
		global.menu_gameplay,
		global.menu_video,
		global.menu_exit
	],
	help  : ""
};


/*
*	Define color scheme
*/
global.colors_text_h1    = c_aqua;
global.colors_text_h2    = c_blue;
global.colors_text_plain = c_white;
global.colors_highlight  = c_orange;
global.colors_harvest    = #F79779;
global.colors_extra      = #FFF899;
global.colors_multiplier = #6DD0F7;
global.colors_top_menu   = [c_green, c_green, c_green, c_green];
global.colors_sub_menu   = [c_green, c_green, c_white, c_white];
global.colors_separator  = [c_black, c_black, c_black, c_black];
global.colors_background = [c_black, c_black, c_black, c_black];

global.colors_banner_classic = [[c_green, c_maroon, c_blue], 
                                [c_olive, c_orange, c_navy]];


/**
* Starting at the origin x and y coordinates, draws a number of boxes equal to sections all of equal width and height separated by a separator and colored using colors.
*
* @arg {real } origin_x  | The x coordinate of the top left corner of the first box
* @arg {real } origin_y  | The y coordinate of the top left corner of the first box
* @arg {real } width     | The width of the banner of boxes to be drawn
* @arg {real } height    | The height of the banner of boxes to be drawn
* @arg {int  } sections  | The number of boxes to be drawn in the banner
* @arg {int  } separator | The number of pixels to put between boxes
* @arg {array} colors    | An array of colors for each box, gradients optional
*/
function gui_draw_banner_boxes_classic(origin_x, origin_y, width, height, sections, separator, colors){
	
	var section_width = round(width / sections);
	
	if (typeof(colors[0]) == "list"){
		for (var i = 0; i < sections; i++){
			var rect_origin_x = origin_x + i * (section_width + separator);
			
			draw_rectangle_colour(origin_x, 
								  origin_y, 
								  origin_x + section_width,
								  origin_y + height,
								  colors[i][0],
								  colors[i][1],
								  colors[i][2],
								  colors[i][3],
								  false);
		}
	}
	else{
		for (var i = 0; i < sections; i++){
			var rect_origin_x = origin_x + i * (section_width + separator);
			
			draw_rectangle_colour(rect_origin_x, 
								  origin_y, 
								  rect_origin_x + section_width,
								  origin_y + height,
								  colors[i],
								  colors[i],
								  colors[i],
								  colors[i],
								  false);
		}
	}
	
}


/**
*
*
*
*/
function menu_action_change_menu(){
	menu_operate_stack(array_push, self.menu_stack, self.menu, self.opt_index);
	self.menu = self.menu.items[self.opt_index];
	self.opt_index = 0;	
}


/**
*
*
*/
function menu_action_change_slider(){
	
}


/**
*(
*
*/
function menu_operate_stack(operation, stack, menu={}, index=NaN){
	if (is_nan(index)){
		operation(stack);
	}
	else{
		operation(stack,
			{
				menu: menu,
				index: index
			});
	}
}


/**
*
* 
* @arg {}  |
*/
function menu_highlight_option(){
	draw_set_color(global.colors_highlight);
}


/**
*
* 
* @arg {}  |
*/
function menu_highlight_reset(){
	draw_set_color(global.colors_text_plain);	
}


/**
*
* 
* @arg {}  |
*/
function menu_return_to_main_menu(){
	
}


/**
*
* 
* @arg {}  |
*/
function menu_game_resume(calling_obj){
	calling_obj.game_control_obj.unpause = true;
}


/**
*
* 
* @arg {}  |
*/
function menu_game_save(){
	
}


/**
*
* 
* @arg {}  |
*/
function menu_master_volume_get(){}


/**
*
* 
* @arg {}  |
*/
function menu_master_volume_set(){}


/**
*
* 
* @arg {}  |
*/
function menu_master_volume_get_options(){}


/**
*
* 
* @arg {}  |
*/
function menu_sfx_volume_get(){}


/**
*
* 
* @arg {}  |
*/
function menu_sfx_volume_set(){}


/**
*
* 
* @arg {}  |
*/
function menu_sfx_volume_get_options(){}


/**
*
* 
* @arg {}  |
*/
function menu_dialogue_volume_get(){}


/**
*
* 
* @arg {}  |
*/
function menu_dialogue_volume_set(){}


/**
*
* 
* @arg {}  |
*/
function menu_dialogue_volume_get_options(){}


/**
*
* 
* @arg {}  |
*/
function menu_music_volume_get(){}


/**
*
* 
* @arg {}  |
*/
function menu_music_volume_set(){}


/**
*
* 
* @arg {}  |
*/
function menu_music_volume_get_options(){}


/**
*
* 
* @arg {}  |
*/
function menu_key_bindings_get(){}


/**
*
* 
* @arg {}  |
*/
function menu_key_bindings_set(){}


/**
*
* 
* @arg {}  |
*/
function menu_key_bindings_get_options(){}


/**
*
* 
* @arg {}  |
*/
function menu_difficulty_get(){}


/**
*
* 
* @arg {}  |
*/
function menu_difficulty_set(){}


/**
*
* 
* @arg {}  |
*/
function menu_difficulty_get_options(){}


/**
*
* 
* @arg {}  |
*/
function menu_resolution_get(){}


/**
*
* 
* @arg {}  |
*/
function menu_resolution_set(){}


/**
*
* 
* @arg {}  |
*/
function menu_resolution_get_options(){}


/**
*
* 
* @arg {}  |
*/
function menu_refresh_rate_get(){}


/**
*
* 
* @arg {}  |
*/
function menu_refresh_rate_set(){}


/**
*
* 
* @arg {}  |
*/
function menu_refresh_rate_get_options(){}


/**
*
* 
* @arg {}  |
*/
function menu_vsync_get(){}


/**
*
* 
* @arg {}  |
*/
function menu_vsync_set(){}


/**
*
* 
* @arg {}  |
*/
function menu_vsync_get_options(){}
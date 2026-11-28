/*
* Author: Josh Blaney
* Date: 11/24/2026
* 
* Description:
* Defines both the colorscheme of the gui menus as well as the 
* functions called when gui interaction occurs.
*
* Functions:
* - gui_draw_banner_boxes_classic(origin_x, origin_y, width, height, sections, separator, colors)
*
* Dependencies
*
*/


/*
*	Define menu schemes
*/

global.options_audio	= [["Master Volume"       , menu_set_master_volume   ], 
                           ["SFX Volume"          , menu_set_sfx_volume      ],
						   ["Dialogue Volume"     , menu_set_dialogue_volume ],
						   ["Music Volume"        , menu_set_music_volume    ]];
						   
global.options_gameplay = [["Key Bindings"        , menu_set_key_bindings    ], 
                           ["Difficulty"          , menu_set_difficulty      ]];
						   
global.options_exit		= [["Resume Game"         , menu_resume_game         ],
                           ["Save Game"           , menu_save_game           ],
						   ["Return to Main Menu" , menu_return_to_main_menu ]];

global.options_video	= [["Resolution"          , menu_set_resolution      ],
                           ["Refresh Rate"        , menu_set_refresh_rate    ],
						   ["Vsync"               , menu_set_vsync           ]];

global.classic_menu = {Gameplay: global.options_gameplay,
					   Video   : global.options_video,
					   Audio   : global.options_audio,
					   Exit    : global.options_exit};

global.classic_keys = ["Gameplay", "Video", "Audio", "Exit"];

/*
*	Define color scheme
*/
global.colors_top_menu   = [c_green, c_green, c_green, c_green];
global.colors_sub_menu   = [c_green, c_green, c_white, c_white];
global.colors_separator  = [c_black, c_black, c_black, c_black];
global.colors_background = [c_black, c_black, c_black, c_black];


/*
* gui_draw_banner_boxes_classic(origin_x, origin_y, width, height, sections, separator, colors)
* Starting at the origin x and y coordinates, draws a number of boxes equal to sections all
* of equal width and height separated by a separator and colored using colors.
*
* inputs:
* - origin_x  (real) : The x coordinate of the top left corner of the first box
* - origin_y  (real) : The y coordinate of the top left corner of the first box
* - width     (real) : The width of the banner of boxes to be drawn
* - height    (real) : The height of the banner of boxes to be drawn
* - sections  (int)  : The number of boxes to be drawn in the banner
* - separator (int)  : The number of pixels to put between boxes
* - colors    (array): An array of colors for each box, gradients optional
* outputs:
* -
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


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function menu_resume_game(){
	self.game_control_obj.unpause = true;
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
function menu_return_to_main_menu(){
	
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
function menu_save_game(){
	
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
function menu_set_master_volume(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function menu_set_sfx_volume(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function menu_set_dialogue_volume(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function menu_set_music_volume(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function menu_set_key_bindings(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function menu_set_difficulty(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function menu_set_resolution(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function menu_set_refresh_rate(){}


/*
*
* 
*
* inputs:
* -
* outputs:
* -
*/
function menu_set_vsync(){}
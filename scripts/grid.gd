extends Node2D

@export var width: int
@export var height: int
@export var x_start: int
@export var y_start: int
@export var offset: int

var all_pieces = [];

var gem = preload("res://scenes/gem.tscn")

var possible_colours = [
	"air",
	"earth",
	"fire",
	"water",
]

var first_selected: Node2D = null;
var allowing_input: bool = true;

# Called when the node enters the scene tree for the first time.
func _ready():
	randomize();
	all_pieces = make_2d_array();
	spawn_pieces();

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func make_2d_array():
	var array = [];
	for x in width:
		array.append([]);
		for y in height:
			array[x].append(null);
	return array

func spawn_pieces():
	for x in width:
		for y in height:
			var rand = floor(randi_range(0, possible_colours.size() - 1));
			var loops = 0;
			while match_at(x, y, possible_colours[rand]) && loops < 100:
				rand = floor(randi_range(0, possible_colours.size() - 1));
				loops += 1;
			
			var piece = gem.instantiate();
			piece.set_colour(possible_colours[rand]);
			piece.connect("gem_selected", gem_selected)
			add_child(piece);
			piece.position = grid_to_pixel(x, y)
			all_pieces[x][y] = piece;

func match_at(col, row, colour):
	if col > 1:
		if all_pieces[col - 1][row] != null && all_pieces[col - 2][row] != null:
			if all_pieces[col - 1][row].colour == colour && all_pieces[col - 2][row].colour == colour:
				return true;
	if row > 1:
		if all_pieces[col][row - 1] != null && all_pieces[col][row  - 2] != null:
			if all_pieces[col][row -1 ].colour == colour && all_pieces[col][row - 2].colour == colour:
				return true;
	return false;
	
func grid_to_pixel(column, row):
	var new_x = x_start + offset * column;
	var new_y = y_start + offset * row;
	return Vector2(new_x, new_y);

func pixel_to_grid(pixel_x, pixel_y):
	var new_x = round((pixel_x - x_start) / offset);
	var new_y = round((pixel_y - y_start) / offset);
	return Vector2(new_x, new_y);

func gem_selected(gem: Node2D) -> void:
	if allowing_input == false:
		return;
	
	if(first_selected == null):
		first_selected = gem
		first_selected.is_selected = true
	else:
		var first_grid = pixel_to_grid(first_selected.position.x, first_selected.position.y);
		var second_grid = pixel_to_grid(gem.position.x, gem.position.y);
		
		var hoizontal_swap = first_grid.y == second_grid.y && abs(first_grid.x - second_grid.x) == 1;
		var vertical_swap = first_grid.x == second_grid.x && abs(first_grid.y - second_grid.y) == 1;
		
		if first_grid == second_grid:
			# Deselect the gem if clicked again
			first_selected = null
			gem.is_selected = false
		elif hoizontal_swap || vertical_swap:
			swap(first_selected, gem);
			first_selected.is_selected = false;
			first_selected = null;
		else:
			# Selected an invalid gem to swap with
			first_selected.is_selected = false
			first_selected = null

func finish_swap():
	var matches = find_matches();
	
	for grid_pos in matches:
		var gem = all_pieces[grid_pos[0]][grid_pos[1]];
		#var rand = floor(randi_range(0, possible_colours.size() - 1));
		#gem.set_colour(possible_colours[rand]);
		gem.get_node("AnimatedSprite2D").visible = false;
	
	self.allowing_input = true;

func swap(first: Node2D, second: Node2D):
	self.allowing_input = false;
	
	var first_grid = pixel_to_grid(first.position.x, first.position.y)
	var second_grid = pixel_to_grid(second.position.x, second.position.y)
	
	# Swap them over in the array
	all_pieces[first_grid.x][first_grid.y] = second
	all_pieces[second_grid.x][second_grid.y] = first
	
	# Tween them moving position
	var time_taken = 0.5;
	var new_first_pos = second.position;
	var new_second_pos = first.position;
	var first_tween = first.create_tween();
	first_tween.tween_property(first, "position", new_first_pos, time_taken);
	var second_tween = first.create_tween();
	second_tween.tween_property(second, "position", new_second_pos, time_taken);
	
	second_tween.tween_callback(finish_swap);
	
func find_matches() -> Array[Vector2i]:
	var matched_tiles: Array[Vector2i] = []
	
	# find horizontal matches
	for row in range(0,height):
		var col: int = 0
		while col < width:
			var current_colour: String = all_pieces[col][row].colour
			if(current_colour == null):
				col += 1
				continue
			
			var match_length: int = 1
			# check to the right
			for next_column in range(col+1, width):
				if( all_pieces[next_column][row].colour == current_colour):
					match_length += 1
				else:
					break
			
			if match_length >= 3:
				for i in range(0,match_length):
					var tile_to_add: Vector2i = Vector2i(col + i, row)
					if tile_to_add not in matched_tiles: # no sets so don't add if it's already there
						matched_tiles.append(Vector2i(col + i, row))
			col += match_length # move past the checked sequence
	
	# find vertical matches
	for col in range(0,width):
		var row: int = 0
		while row < height:
			var current_colour: String = all_pieces[col][row].colour
			if(current_colour == null):
				row += 1
				continue
			
			var match_length: int = 1
			# check downwards
			for next_row in range(row+1, height):
				if( all_pieces[col][next_row].colour == current_colour):
					match_length += 1
				else:
					break
				
			if match_length >= 3:
				for i in range(0, match_length):
					var tile_to_add: Vector2i = Vector2i(col, row + i)
					if tile_to_add not in matched_tiles: # no sets so don't add if it's already theree
						matched_tiles.append(Vector2i(col, row+i))
			row += match_length # move past the checked sequence	
	return matched_tiles

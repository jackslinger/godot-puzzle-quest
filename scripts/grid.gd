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

var first_selected: Node2D = null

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
			# var piece = possible_pieces[rand].instance();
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
	if(first_selected == null):
		first_selected = gem
		first_selected.is_selected = true

extends Node2D

var colour: String
@export var is_selected: bool: set = set_is_selected
signal gem_selected(gem: Node2D)

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func set_is_selected(new_value: bool):
	is_selected = new_value
	$Selector.visible = new_value
	

func set_colour(colour):
	self.colour = colour;
	match colour:
		"air":
			self.get_node("AnimatedSprite2D").frame = 0;
		"earth":
			self.get_node("AnimatedSprite2D").frame = 1;
		"fire":
			self.get_node("AnimatedSprite2D").frame = 2;
		"water":
			self.get_node("AnimatedSprite2D").frame = 3;
		


func _on_area_2d_input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			print("gem selected sent from gem")
			emit_signal("gem_selected", self)

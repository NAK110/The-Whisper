extends Node2D

@onready var sprite = $Sprite2D
@onready var mat = sprite.material
@onready var interact_label: Label = $DetectionArea/Label


@export var paper_color : String

var erase_progress = 0.0
var max_erase_steps = 6

func _ready():
	#paper_color = "green"
	print("Paper initialized with color:", paper_color)
	add_to_group("papers")
	interact_label.visible = false
	match paper_color:
		"red":
			sprite.modulate = Color.RED
		"blue":
			sprite.modulate = Color.BLUE
		"green":
			sprite.modulate = Color.GREEN
			
func _on_detection_area_body_entered(body) -> void:
	if body.is_in_group("players") and not self.get_parent().is_in_group("players"):
		interact_label.visible = true

func _on_detection_area_body_exited(body) -> void:
	if body.is_in_group("players"):
		interact_label.visible = false
	
func erase_step():
	if erase_progress < 1.0:
		erase_progress += 1.0 / max_erase_steps
		mat.set_shader_parameter("erase_progress", erase_progress)
		if erase_progress >= 1.0:
			queue_free()  # Remove the paper when fully erased

extends StaticBody2D

@onready var sprite = $AnimatedSprite2D
var erase_progress = 0
var max_erase_steps = 10  # Total frames of the erasing animation
var is_erased = false
@export var required_paper_color : String
@onready var interact_label: Label = $DetectionArea/Label

func _ready():
	#required_paper_color = "green"
	print("Pentagram initialized with required paper color:", required_paper_color)
	add_to_group("pentagrams")
	interact_label.visible = false
	
func _on_detection_area_body_entered(body) -> void:
	if body.is_in_group("players"):
		interact_label.visible = true


func _on_detection_area_body_exited(body) -> void:
	if body.is_in_group("players"):
		interact_label.visible = false

func erase_step(player):
	if player.carrying_paper and player.carrying_paper.paper_color == required_paper_color:
		if erase_progress < 30:  
			erase_progress += 1  
			var new_frame = int((erase_progress / 30.0) * max_erase_steps)
			if new_frame > sprite.frame:
				sprite.frame = new_frame

		if erase_progress >= 30:
			queue_free()  # Remove pentagram
			player.carrying_paper.queue_free()  # Remove the paper
			player.carrying_paper = null
			is_erased = true
			GameManager.increase_pentagram_count()  # <-- Call GameManager
			print("Pentagram erased!")
	else:
		print("Wrong paper color!")

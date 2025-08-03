extends Panel

@onready var health_spirte: AnimatedSprite2D = $AnimatedSprite2D

func update_health(health):
	var frame_count = health_spirte.sprite_frames.get_frame_count("default")  # Should be 7
	var frame_index = int((frame_count - 1) * (1 - (health / 14.0)))  # Inverted calculation
	health_spirte.frame = max(0, min(frame_index, frame_count - 1))  # Clamping for safety

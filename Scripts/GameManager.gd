extends Node

var pentagrams_erased = 0  # Counter for erased pentagrams
	
func increase_pentagram_count():
	pentagrams_erased += 1
	print("Pentagrams erased:", pentagrams_erased)

	if pentagrams_erased >= 3:
		trigger_win()

func trigger_win():
	get_tree().change_scene_to_file("res://Scenes/you_survived.tscn")

extends Node2D

@onready var enemy = $Enemy2
@onready var player = $Player

func _process(_delta):
	enemy.set_target(player.global_position)

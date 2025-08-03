extends CharacterBody2D

@export var speed = 100

@onready var Walking = $Walking
@onready var Idle = $Idle
@onready var FootstepPlayer = $FootstepSound
@export var max_health := 14
var current_health

@onready var health_ui = get_tree().get_first_node_in_group("HealthUI")

var footstep_sounds = [
	preload("res://Footsteps_on_Tiles/Steps_tiles-001.ogg"),
	preload("res://Footsteps_on_Tiles/Steps_tiles-002.ogg"),
	preload("res://Footsteps_on_Tiles/Steps_tiles-003.ogg"),
	preload("res://Footsteps_on_Tiles/Steps_tiles-004.ogg"),
	preload("res://Footsteps_on_Tiles/Steps_tiles-005.ogg"),
	preload("res://Footsteps_on_Tiles/Steps_tiles-006.ogg"),
	preload("res://Footsteps_on_Tiles/Steps_tiles-007.ogg"),
	preload("res://Footsteps_on_Tiles/Steps_tiles-008.ogg"),
	preload("res://Footsteps_on_Tiles/Steps_tiles-009.ogg"),
	preload("res://Footsteps_on_Tiles/Steps_tiles-010.ogg")
]

var step_timer = 0.0
var step_interval = 0.5  # Adjust based on speed
var carrying_paper = null
var paper_node = null  # Reference to the picked-up paper

func _ready():
	add_to_group("players")
	current_health = max_health

func take_damage(amount):
	current_health -= amount
	print(current_health)
	if health_ui:
		print("Health UI Found")
		health_ui.update_health(current_health)
	if current_health <= 0: 
		die()
		
func die():
	get_tree().change_scene_to_file("res://Scenes/game_over.tscn")

func _physics_process(delta):
	var input_direction = Input.get_vector("Left", "Right", "Up", "Down")
	velocity = input_direction * speed

	if input_direction == Vector2.ZERO:  # No movement → idle animation
		Idle.visible = true
		Walking.visible = false
	else:  # Movement detected → walking animation
		Idle.visible = false
		Walking.visible = true

		if input_direction.x < 0:  # Left
			Walking.play("W")
			Idle.play("W")
		elif input_direction.x > 0:  # Right
			Walking.play("E")
			Idle.play("E")
		elif input_direction.y < 0:  # Up
			Walking.play("N")
			Idle.play("N")
		elif input_direction.y > 0:  # Down
			Walking.play("S")
			Idle.play("S")

		# Play footstep sound at intervals
		step_timer -= delta
		if step_timer <= 0:
			play_footstep()
			step_timer = step_interval

	move_and_slide()

	# If carrying the paper, update its position
	if carrying_paper and paper_node:
		paper_node.global_position = global_position + Vector2(16, -16)  # Adjust position

func play_footstep():
	if FootstepPlayer and not FootstepPlayer.playing:
		FootstepPlayer.stream = footstep_sounds.pick_random()
		FootstepPlayer.play()

func _process(_delta): 
	if Input.is_action_just_pressed("pick_up"):
		var paper = get_nearest_paper()
		if paper:
			if carrying_paper:
				drop_paper()
			pick_up_paper(paper)

	if Input.is_action_just_pressed("erase_pentagram"):
		var pentagram = get_nearest_pentagram()
		if pentagram:
			pentagram.erase_step(self)
			
# Interaction System
func _input(event):
	if event.is_action_pressed("Interact"):
		if not carrying_paper:
			var paper = find_paper_in_range()
			if paper:
				pick_up_paper(paper)
				paper.get_node("DetectionArea/Label").visible = false
		else:
			var pentagram = find_pentagram_in_range()
			if pentagram:
				start_puzzle(pentagram)
				pentagram.get_node("DetectionArea/Label").visible = true

func find_pentagram_in_range():
	for body in get_tree().get_nodes_in_group("pentagrams"):
		if global_position.distance_to(body.global_position) <= 32.0:
			return body
	return null

func start_puzzle(pentagram):
	if carrying_paper and not pentagram.is_erased:
		pentagram.erase_step(self)  # Pass 'self' (player) here
		if paper_node:
			paper_node.erase_step()  # Also erase the paper


func find_paper_in_range():
	# Find the closest paper object in range
	for body in get_tree().get_nodes_in_group("papers"):
		if global_position.distance_to(body.global_position) <= 32.0:
			return body
	return null

func pick_up_paper(paper):
	carrying_paper = paper
	paper.reparent(self)  # Attach paper to player
	paper.position = Vector2(0, -20)  
	paper.get_node("DetectionArea/Label").visible = false  # Hide label

func drop_paper():
	carrying_paper.reparent(get_parent())  # Drop back in world
	carrying_paper = null

func get_nearest_paper():
	for p in get_tree().get_nodes_in_group("papers"):
		if global_position.distance_to(p.global_position) < 20:
			return p
	return null

func get_nearest_pentagram():
	for p in get_tree().get_nodes_in_group("pentagrams"):
		if global_position.distance_to(p.global_position) < 20:
			return p
	return null

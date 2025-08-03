extends CharacterBody2D

@export var speed := 75.0
@export var chase_distance := 200.0  # Start following the player
@export var attack_distance := 30.0  # Attack when this close
@export var attack_cooldown := 1.5  # Time between attacks

@onready var navigation_agent := $NavigationAgent2D
@onready var animation := $AnimatedSprite2D
@onready var attack_timer := $AttackTimer
@onready var enemy_run: AudioStreamPlayer2D = $EnemyRun
@onready var enemy_hit: AudioStreamPlayer2D = $EnemyHit
@onready var player := get_tree().get_first_node_in_group("players")
@onready var spawn_timer: Timer = $SpawnTimer
var stuck_timer = 0.0
var last_position = Vector2.ZERO

enum State { IDLE, WALK, ATTACK }  # Define enemy states
var current_state = State.IDLE  # Start with idle
var target_position: Vector2

	
func _ready():
	# Hide enemy and disable movement before spawn
	visible = false
	set_physics_process(false)
	set_process(false)
	
	# Start the spawn timer
	spawn_timer.wait_time = 20.0 
	spawn_timer.one_shot = true
	spawn_timer.start()

func _on_spawn_timer_timeout() -> void:
	# Enable enemy after timer ends
	visible = true
	set_physics_process(true)
	set_process(true)

	# Initialize enemy behavior
	navigation_agent.avoidance_enabled = true
	navigation_agent.path_desired_distance = 4.0
	navigation_agent.target_desired_distance = 8.0
	randomize_spawn_position()
	attack_timer.wait_time = attack_cooldown
	attack_timer.start()
	update_animation()

func _process(_delta):
	if player:
		target_position = player.global_position
		var distance_to_player = global_position.distance_to(target_position)
		var direction = global_position.direction_to(target_position)
		if direction.x > 0:
			flip_sprite(true)
		else:
			flip_sprite(false)
		if distance_to_player <= chase_distance:
			navigation_agent.target_position = target_position  # Update path
			
			if not enemy_run.playing:
				enemy_run.play()
			if distance_to_player > attack_distance:
				current_state = State.WALK
				move_towards_target()
			else:
				current_state = State.ATTACK
				attack_player()
		else:
			current_state = State.IDLE  # If player is too far, idle

	update_animation()  # Update animation based on state

func move_towards_target():
	var next_position = navigation_agent.get_next_path_position()
	var direction = (next_position - global_position).normalized()
	
	if global_position.distance_to(last_position) < 1.0:
		stuck_timer += 1.0
	else:
		stuck_timer = 0.0  # Reset if moving normally
	
	if stuck_timer > 15.0:  # If stuck for too long
		navigation_agent.target_position = player.global_position  # Recalculate path
		stuck_timer = 0.0
	
	last_position = global_position  # Store the last position
	velocity = direction * speed
	move_and_slide()

func attack_player():
	if attack_timer.is_stopped():
		velocity = Vector2.ZERO
		attack_timer.start()
		
		if player: 
			player.take_damage(1)
			enemy_hit.play()

func _on_attack_timer_timeout():
	attack_player()

func update_animation():
	match current_state:
		State.IDLE:
			animation.play("Idle")
		State.WALK:
			animation.play("Walk")
		State.ATTACK:
			animation.play("Attack")

func flip_sprite(flip: bool):
	if flip:
		$AnimatedSprite2D.flip_h = true
		$AnimatedSprite2D.offset.x = 75
	else:
		$AnimatedSprite2D.flip_h = false
		$AnimatedSprite2D.offset.x = 0

func randomize_spawn_position():
	var tilemap_layer = get_parent().get_node("TileMap/Layer 0")  # Adjust path if needed
	
	# Define a specific spawn tile (replace with your desired coordinates)
	var spawn_tile = Vector2i(10, 5)  # Change this to your preferred tile position
	
	# Ensure the tile is walkable before setting the position
	var tile_data = tilemap_layer.get_cell_tile_data(spawn_tile)
	if tile_data and tile_data.get_custom_data("walkable"):
		global_position = tilemap_layer.map_to_local(spawn_tile)
	else:
		print("Error: The specified spawn tile is not walkable!")

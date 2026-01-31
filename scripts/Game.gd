extends Node2D

enum GameState { TITLE, PLAYING, DEAD }

const TILE_SIZE := 32

var state: GameState = GameState.TITLE
var distance: int = 0
var high_score: int = 0
var base_scroll_speed: float = 30.0
var scroll_speed: float = 30.0

@onready var world: Node2D = $World
@onready var world_generator: Node2D = $World/WorldGenerator
@onready var frog: Area2D = $World/Frog
@onready var distance_label: Label = $HUD/DistanceLabel
@onready var high_score_label: Label = $HUD/HighScoreLabel

func _ready() -> void:
	update_hud()
	frog.died.connect(_on_frog_died)
	frog.moved_up.connect(_on_frog_moved_up)

func _process(delta: float) -> void:
	match state:
		GameState.TITLE:
			if Input.is_action_just_pressed("ui_accept"):
				start_game()
		GameState.PLAYING:
			# Auto-scroll
			world_generator.update_scroll(delta, scroll_speed)

			# Move frog down with scroll (in world space)
			frog.position.y += scroll_speed * delta

			# Check if frog pushed off bottom
			if frog.position.y > 480:
				frog.die()

			# Update scroll speed based on distance
			scroll_speed = base_scroll_speed + distance * 0.1
			scroll_speed = min(scroll_speed, 120.0)  # Cap max speed

		GameState.DEAD:
			if Input.is_action_just_pressed("ui_accept"):
				restart_game()

func start_game() -> void:
	state = GameState.PLAYING
	distance = 0
	scroll_speed = base_scroll_speed
	update_hud()

func restart_game() -> void:
	world_generator.reset()
	frog.reset()
	distance = 0
	scroll_speed = base_scroll_speed
	state = GameState.PLAYING
	update_hud()

func _on_frog_died() -> void:
	state = GameState.DEAD
	if distance > high_score:
		high_score = distance
	update_hud()

func _on_frog_moved_up() -> void:
	distance += 1
	world_generator.set_distance(distance)
	update_hud()

func update_hud() -> void:
	distance_label.text = str(distance)
	high_score_label.text = "Best: " + str(high_score)

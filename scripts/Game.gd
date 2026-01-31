extends Node2D

enum GameState { TITLE, PLAYING, DEAD }

const TILE_SIZE := 32
const GRID_WIDTH := 10
const GRID_HEIGHT := 15

var state: GameState = GameState.TITLE
var distance: int = 0
var high_score: int = 0
var scroll_speed: float = 30.0

@onready var world: Node2D = $World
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
			pass
		GameState.DEAD:
			if Input.is_action_just_pressed("ui_accept"):
				restart_game()

func start_game() -> void:
	state = GameState.PLAYING
	distance = 0
	update_hud()

func restart_game() -> void:
	frog.reset()
	distance = 0
	state = GameState.PLAYING
	update_hud()

func _on_frog_died() -> void:
	state = GameState.DEAD
	if distance > high_score:
		high_score = distance
	update_hud()

func _on_frog_moved_up() -> void:
	distance += 1
	update_hud()

func update_hud() -> void:
	distance_label.text = str(distance)
	high_score_label.text = "Best: " + str(high_score)

extends Node2D

enum GameState { TITLE, PLAYING, DEAD }

const TILE_SIZE := 32
const GRID_WIDTH := 10  # 320px wide
const GRID_HEIGHT := 15  # 480px tall

var state: GameState = GameState.TITLE
var distance: int = 0
var high_score: int = 0
var scroll_speed: float = 30.0

@onready var world: Node2D = $World
@onready var distance_label: Label = $HUD/DistanceLabel
@onready var high_score_label: Label = $HUD/HighScoreLabel

func _ready() -> void:
	distance_label.text = "0"
	high_score_label.text = "Best: 0"

func _process(delta: float) -> void:
	if state == GameState.TITLE:
		if Input.is_action_just_pressed("ui_accept"):
			start_game()

func start_game() -> void:
	state = GameState.PLAYING
	distance = 0
	update_hud()

func update_hud() -> void:
	distance_label.text = str(distance)
	high_score_label.text = "Best: " + str(high_score)

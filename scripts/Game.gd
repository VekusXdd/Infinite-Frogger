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
@onready var death_overlay: CanvasLayer = $DeathOverlay
@onready var death_score_label: Label = $DeathOverlay/ScoreLabel
@onready var new_best_label: Label = $DeathOverlay/NewBestLabel
@onready var title_overlay: CanvasLayer = $TitleOverlay
@onready var title_high_score_label: Label = $TitleOverlay/HighScoreLabel

func _ready() -> void:
	update_hud()
	death_overlay.visible = false
	title_overlay.visible = true
	frog.died.connect(_on_frog_died)
	frog.moved_up.connect(_on_frog_moved_up)
	# Hide game elements on title
	world.visible = false
	$HUD.visible = false

func _process(delta: float) -> void:
	match state:
		GameState.TITLE:
			if Input.is_action_just_pressed("ui_accept"):
				start_game()
		GameState.PLAYING:
			world_generator.update_scroll(delta, scroll_speed)
			frog.position.y += scroll_speed * delta

			if frog.position.y > 480:
				frog.die()

			scroll_speed = base_scroll_speed + distance * 0.1
			scroll_speed = min(scroll_speed, 120.0)

		GameState.DEAD:
			if Input.is_action_just_pressed("ui_accept"):
				restart_game()

func start_game() -> void:
	title_overlay.visible = false
	world.visible = true
	$HUD.visible = true
	state = GameState.PLAYING
	distance = 0
	scroll_speed = base_scroll_speed
	update_hud()

func restart_game() -> void:
	death_overlay.visible = false
	world_generator.reset()
	frog.reset()
	distance = 0
	scroll_speed = base_scroll_speed
	state = GameState.PLAYING
	update_hud()

func _on_frog_died() -> void:
	state = GameState.DEAD
	var is_new_best := distance > high_score
	if is_new_best:
		high_score = distance

	death_score_label.text = str(distance)
	new_best_label.visible = is_new_best
	death_overlay.visible = true
	update_hud()

func _on_frog_moved_up() -> void:
	distance += 1
	world_generator.set_distance(distance)
	update_hud()

func update_hud() -> void:
	distance_label.text = str(distance)
	high_score_label.text = "Best: " + str(high_score)
	title_high_score_label.text = "Best: " + str(high_score)

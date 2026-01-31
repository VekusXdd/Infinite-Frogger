extends Area2D

signal died
signal moved_up

const TILE_SIZE := 32
const GRID_WIDTH := 10

var grid_pos := Vector2i(4, 12)  # Start near bottom center
var is_moving := false
var on_platform: Node2D = null

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	snap_to_grid()

func _process(_delta: float) -> void:
	if is_moving:
		return

	var direction := Vector2i.ZERO

	if Input.is_action_just_pressed("ui_up"):
		direction = Vector2i(0, -1)
		sprite.frame = 0
	elif Input.is_action_just_pressed("ui_down"):
		direction = Vector2i(0, 1)
		sprite.frame = 4
	elif Input.is_action_just_pressed("ui_left"):
		direction = Vector2i(-1, 0)
		sprite.frame = 6
	elif Input.is_action_just_pressed("ui_right"):
		direction = Vector2i(1, 0)
		sprite.frame = 2

	if direction != Vector2i.ZERO:
		try_move(direction)

func try_move(direction: Vector2i) -> void:
	var new_pos := grid_pos + direction

	# Clamp horizontal bounds
	new_pos.x = clamp(new_pos.x, 0, GRID_WIDTH - 1)

	# Check if actually moving up
	var moving_up := direction.y < 0 and new_pos != grid_pos

	grid_pos = new_pos
	snap_to_grid()

	if moving_up:
		moved_up.emit()

func snap_to_grid() -> void:
	position = Vector2(grid_pos.x * TILE_SIZE + TILE_SIZE / 2, grid_pos.y * TILE_SIZE + TILE_SIZE / 2)

func die() -> void:
	died.emit()

func reset() -> void:
	grid_pos = Vector2i(4, 12)
	on_platform = null
	snap_to_grid()

extends Area2D

signal died
signal moved_up

const TILE_SIZE := 32
const GRID_WIDTH := 10

var grid_pos := Vector2i(4, 12)
var is_dead := false
var on_platform: Area2D = null

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	snap_to_grid()
	collision_layer = 1  # frog layer
	collision_mask = 2 | 4  # deadly + platform layers
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _process(delta: float) -> void:
	if is_dead:
		return

	# Ride platform
	if on_platform:
		position.x += on_platform.get_parent().speed * on_platform.get_parent().direction * delta
		# Update grid_pos based on actual position
		grid_pos.x = int(position.x / TILE_SIZE)

	handle_input()

func handle_input() -> void:
	var direction := Vector2i.ZERO

	if Input.is_action_just_pressed("move_up"):
		direction = Vector2i(0, -1)
		sprite.frame = 0
	elif Input.is_action_just_pressed("move_down"):
		direction = Vector2i(0, 1)
		sprite.frame = 4
	elif Input.is_action_just_pressed("move_left"):
		direction = Vector2i(-1, 0)
		sprite.frame = 6
	elif Input.is_action_just_pressed("move_right"):
		direction = Vector2i(1, 0)
		sprite.frame = 2

	if direction != Vector2i.ZERO:
		try_move(direction)

func try_move(direction: Vector2i) -> void:
	var new_pos := grid_pos + direction
	new_pos.x = clamp(new_pos.x, 0, GRID_WIDTH - 1)

	var moving_up := direction.y < 0 and new_pos.y < grid_pos.y

	grid_pos = new_pos
	on_platform = null  # Leave platform when hopping
	snap_to_grid()

	if moving_up:
		moved_up.emit()

func snap_to_grid() -> void:
	position = Vector2(grid_pos.x * TILE_SIZE + TILE_SIZE / 2, grid_pos.y * TILE_SIZE + TILE_SIZE / 2)

func _on_area_entered(area: Area2D) -> void:
	if is_dead:
		return

	# Platform takes priority
	if area.collision_layer & 4:  # platform layer
		on_platform = area
		return

	# Deadly only if not on platform
	if area.collision_layer & 2:  # deadly layer
		if on_platform == null:
			die()

func _on_area_exited(area: Area2D) -> void:
	if area == on_platform:
		on_platform = null

func die() -> void:
	if is_dead:
		return
	is_dead = true
	sprite.frame = 7  # Death frame
	died.emit()

func reset() -> void:
	is_dead = false
	grid_pos = Vector2i(4, 12)
	on_platform = null
	snap_to_grid()
	sprite.frame = 0

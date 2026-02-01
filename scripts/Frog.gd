extends Area2D

signal died
signal moved_up

const TILE_SIZE := 32
const GRID_WIDTH := 10
const SWIPE_THRESHOLD := 30.0

var grid_pos := Vector2i(4, 12)
var is_dead := false
var on_platform: Area2D = null
var touch_start: Vector2 = Vector2.ZERO
var is_touching := false

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	snap_to_grid()
	collision_layer = 1
	collision_mask = 6
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _process(delta: float) -> void:
	if is_dead:
		return

	if on_platform:
		position.x += on_platform.get_parent().speed * on_platform.get_parent().direction * delta
		grid_pos.x = int(position.x / TILE_SIZE)

	handle_input()

func _input(event: InputEvent) -> void:
	if is_dead:
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			touch_start = event.position
			is_touching = true
		else:
			is_touching = false

	elif event is InputEventScreenDrag and is_touching:
		var swipe: Vector2 = event.position - touch_start
		if swipe.length() > SWIPE_THRESHOLD:
			is_touching = false
			var direction := get_swipe_direction(swipe)
			if direction != Vector2i.ZERO:
				try_move(direction)
				set_sprite_for_direction(direction)

func get_swipe_direction(swipe: Vector2) -> Vector2i:
	if abs(swipe.x) > abs(swipe.y):
		return Vector2i(1, 0) if swipe.x > 0 else Vector2i(-1, 0)
	else:
		return Vector2i(0, 1) if swipe.y > 0 else Vector2i(0, -1)

func set_sprite_for_direction(direction: Vector2i) -> void:
	sprite.frame = 0
	if direction == Vector2i(0, -1):
		sprite.rotation_degrees = 0
	elif direction == Vector2i(0, 1):
		sprite.rotation_degrees = 180
	elif direction == Vector2i(-1, 0):
		sprite.rotation_degrees = -90
	elif direction == Vector2i(1, 0):
		sprite.rotation_degrees = 90

func handle_input() -> void:
	var direction := Vector2i.ZERO

	if Input.is_action_just_pressed("move_up"):
		direction = Vector2i(0, -1)
	elif Input.is_action_just_pressed("move_down"):
		direction = Vector2i(0, 1)
	elif Input.is_action_just_pressed("move_left"):
		direction = Vector2i(-1, 0)
	elif Input.is_action_just_pressed("move_right"):
		direction = Vector2i(1, 0)

	if direction != Vector2i.ZERO:
		set_sprite_for_direction(direction)
		try_move(direction)

func try_move(direction: Vector2i) -> void:
	var new_pos := grid_pos + direction
	new_pos.x = clamp(new_pos.x, 0, GRID_WIDTH - 1)

	var moving_up := direction.y < 0 and new_pos.y < grid_pos.y

	grid_pos = new_pos
	on_platform = null

	# Snap X to grid column, move Y relative to current position
	position.x = grid_pos.x * TILE_SIZE + TILE_SIZE / 2
	position.y += direction.y * TILE_SIZE

	if moving_up:
		moved_up.emit()

func snap_to_grid() -> void:
	position = Vector2(grid_pos.x * TILE_SIZE + TILE_SIZE / 2, grid_pos.y * TILE_SIZE + TILE_SIZE / 2)

func _on_area_entered(area: Area2D) -> void:
	if is_dead:
		return

	if area.collision_layer & 4:
		on_platform = area
		return

	if area.collision_layer & 2:
		if on_platform == null:
			die()

func _on_area_exited(area: Area2D) -> void:
	if area == on_platform:
		on_platform = null

func die() -> void:
	if is_dead:
		return
	is_dead = true
	sprite.frame = 7
	died.emit()

func reset() -> void:
	is_dead = false
	grid_pos = Vector2i(4, 12)
	on_platform = null
	is_touching = false
	snap_to_grid()
	sprite.frame = 0
	sprite.rotation_degrees = 0

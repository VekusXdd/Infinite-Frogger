extends Node2D

const TILE_SIZE := 32
const GRID_WIDTH := 10
const GRID_HEIGHT := 15
const SCREEN_HEIGHT := 480
const BUFFER_ROWS := 5

var safe_row_scene := preload("res://scenes/rows/SafeRow.tscn")
var road_row_scene := preload("res://scenes/rows/RoadRow.tscn")
var river_row_scene := preload("res://scenes/rows/RiverRow.tscn")

var rows: Array[Node2D] = []
var next_row_y: float = 0.0
var current_distance: int = 0

# Chunk tracking
var in_chunk := false
var chunk_type: int = 0  # 0 = road, 1 = river
var chunk_remaining: int = 0

func _ready() -> void:
	generate_initial_rows()

func generate_initial_rows() -> void:
	# Start with safe rows at bottom for frog spawn area
	for i in range(3):
		spawn_row_at(GRID_HEIGHT - 1 - i, "safe")

	# Fill rest of screen
	next_row_y = (GRID_HEIGHT - 4) * TILE_SIZE
	while next_row_y > -BUFFER_ROWS * TILE_SIZE:
		spawn_next_row()

func spawn_next_row() -> void:
	var row_type := decide_row_type()
	var row: Node2D

	match row_type:
		"safe":
			row = safe_row_scene.instantiate()
		"road":
			row = road_row_scene.instantiate()
			var dir := 1 if randi() % 2 == 0 else -1
			var speed := randf_range(40.0, 80.0) + current_distance * 0.05
			var interval := randf_range(1.5, 2.5) - current_distance * 0.001
			interval = max(interval, 0.8)
			var allow_trucks := current_distance >= 750
			var bidir := current_distance >= 300
			row.setup(dir, speed, interval, allow_trucks, bidir)
		"river":
			row = river_row_scene.instantiate()
			var dir := 1 if randi() % 2 == 0 else -1
			var speed := randf_range(30.0, 60.0) + current_distance * 0.03
			var interval := randf_range(2.0, 3.0) - current_distance * 0.001
			interval = max(interval, 1.0)
			var allow_crocs := current_distance >= 500
			row.setup(dir, speed, interval, allow_crocs)

	row.position.y = next_row_y
	add_child(row)
	rows.append(row)
	next_row_y -= TILE_SIZE

func spawn_row_at(grid_y: int, type: String) -> void:
	var row: Node2D
	match type:
		"safe":
			row = safe_row_scene.instantiate()
		"road":
			row = road_row_scene.instantiate()
			row.setup(1, 50.0, 2.0)
		"river":
			row = river_row_scene.instantiate()
			row.setup(1, 40.0, 2.5)

	row.position.y = grid_y * TILE_SIZE
	add_child(row)
	rows.append(row)

func decide_row_type() -> String:
	if not in_chunk:
		# Start new chunk
		in_chunk = true
		chunk_type = randi() % 2
		chunk_remaining = randi_range(2, 4)

	if chunk_remaining > 0:
		chunk_remaining -= 1
		if chunk_remaining == 0:
			in_chunk = false
			return "safe"  # Safe row between chunks
		return "road" if chunk_type == 0 else "river"

	return "safe"

func update_scroll(delta: float, scroll_speed: float) -> void:
	for row in rows:
		row.position.y += scroll_speed * delta

	# Remove rows that scrolled off bottom
	var rows_to_remove: Array[Node2D] = []
	for row in rows:
		if row.position.y > SCREEN_HEIGHT + TILE_SIZE:
			rows_to_remove.append(row)

	for row in rows_to_remove:
		rows.erase(row)
		row.queue_free()

	# Spawn new rows at top if the topmost row isn't high enough
	if rows.size() > 0:
		var min_y: float = rows[0].position.y
		for row in rows:
			if row.position.y < min_y:
				min_y = row.position.y

		while min_y > -BUFFER_ROWS * TILE_SIZE:
			spawn_next_row()
			min_y = next_row_y + TILE_SIZE

func set_distance(dist: int) -> void:
	current_distance = dist

func reset() -> void:
	for row in rows:
		row.queue_free()
	rows.clear()
	next_row_y = 0.0
	current_distance = 0
	in_chunk = false
	chunk_remaining = 0
	generate_initial_rows()

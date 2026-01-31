extends Node2D

const TILE_SIZE := 32
const GRID_WIDTH := 10
const SCREEN_WIDTH := 320

enum RowType { SAFE, ROAD, RIVER }
var row_type := RowType.RIVER

var platform_direction: int = 1
var platform_speed: float = 40.0
var spawn_interval: float = 2.5

@onready var tiles: Node2D = $Tiles
@onready var platforms: Node2D = $Platforms
@onready var water_zone: Area2D = $WaterZone

var log_scene := preload("res://scenes/obstacles/Log.tscn")
var spawn_timer: float = 0.0

func _ready() -> void:
	generate_tiles()
	spawn_initial_platforms()
	water_zone.area_entered.connect(_on_water_entered)

func generate_tiles() -> void:
	for x in range(GRID_WIDTH):
		var tile := Sprite2D.new()
		tile.texture = preload("res://Assets/tiles.png")
		tile.region_enabled = true
		tile.region_rect = Rect2(0, 0, 32, 32)  # Blue water tile
		tile.position = Vector2(x * TILE_SIZE + TILE_SIZE / 2, TILE_SIZE / 2)
		tiles.add_child(tile)

func spawn_initial_platforms() -> void:
	var num_logs := randi_range(2, 3)
	var spacing := SCREEN_WIDTH / (num_logs + 1)
	for i in range(num_logs):
		var log := log_scene.instantiate()
		log.direction = platform_direction
		log.speed = platform_speed
		log.position = Vector2((i + 1) * spacing, TILE_SIZE / 2)
		platforms.add_child(log)

func _process(delta: float) -> void:
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_platform()

	# Remove platforms that are off screen
	for platform in platforms.get_children():
		if platform_direction > 0 and platform.position.x > SCREEN_WIDTH + 50:
			platform.queue_free()
		elif platform_direction < 0 and platform.position.x < -50:
			platform.queue_free()

func spawn_platform() -> void:
	var log := log_scene.instantiate()
	log.direction = platform_direction
	log.speed = platform_speed
	if platform_direction > 0:
		log.position = Vector2(-40, TILE_SIZE / 2)
	else:
		log.position = Vector2(SCREEN_WIDTH + 40, TILE_SIZE / 2)
	platforms.add_child(log)

func _on_water_entered(area: Area2D) -> void:
	# Check if it's the frog and NOT on a platform
	if area.collision_layer & 1:  # frog layer
		# Give a tiny delay to check platform collision
		await get_tree().create_timer(0.01).timeout
		if area.on_platform == null:
			area.die()

func setup(direction: int, speed: float, interval: float) -> void:
	platform_direction = direction
	platform_speed = speed
	spawn_interval = interval

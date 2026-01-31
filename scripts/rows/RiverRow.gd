extends Node2D

const TILE_SIZE := 32
const GRID_WIDTH := 10
const SCREEN_WIDTH := 320

enum RowType { SAFE, ROAD, RIVER }
var row_type := RowType.RIVER

var platform_direction: int = 1
var platform_speed: float = 40.0
var spawn_interval: float = 2.5
var allow_crocodiles := false

@onready var tiles: Node2D = $Tiles
@onready var platforms: Node2D = $Platforms
@onready var water_zone: Area2D = $WaterZone

var log_scene := preload("res://scenes/obstacles/Log.tscn")
var lilypad_scene := preload("res://scenes/obstacles/Lilypad.tscn")
var crocodile_scene := preload("res://scenes/obstacles/Crocodile.tscn")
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
		tile.region_rect = Rect2(0, 0, 32, 32)
		tile.position = Vector2(x * TILE_SIZE + TILE_SIZE / 2, TILE_SIZE / 2)
		tiles.add_child(tile)

func spawn_initial_platforms() -> void:
	var num_platforms := randi_range(2, 4)
	var spacing := SCREEN_WIDTH / (num_platforms + 1)
	for i in range(num_platforms):
		var platform := create_random_platform()
		platform.position = Vector2((i + 1) * spacing, TILE_SIZE / 2)
		platforms.add_child(platform)

func create_random_platform() -> Node2D:
	var platform: Node2D
	var roll := randf()

	if allow_crocodiles and roll < 0.2:  # 20% crocs when allowed
		platform = crocodile_scene.instantiate()
	elif roll < 0.7:  # 50% logs
		platform = log_scene.instantiate()
	else:  # 30% lilypads
		platform = lilypad_scene.instantiate()

	platform.direction = platform_direction
	platform.speed = platform_speed
	return platform

func _process(delta: float) -> void:
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_platform()

	for platform in platforms.get_children():
		if platform_direction > 0 and platform.position.x > SCREEN_WIDTH + 50:
			platform.queue_free()
		elif platform_direction < 0 and platform.position.x < -50:
			platform.queue_free()

func spawn_platform() -> void:
	var platform := create_random_platform()
	if platform_direction > 0:
		platform.position = Vector2(-40, TILE_SIZE / 2)
	else:
		platform.position = Vector2(SCREEN_WIDTH + 40, TILE_SIZE / 2)
	platforms.add_child(platform)

func _on_water_entered(area: Area2D) -> void:
	if area.collision_layer & 1:
		await get_tree().create_timer(0.01).timeout
		if area.on_platform == null:
			area.die()

func setup(direction: int, speed: float, interval: float, crocs: bool = false) -> void:
	platform_direction = direction
	platform_speed = speed
	spawn_interval = interval
	allow_crocodiles = crocs

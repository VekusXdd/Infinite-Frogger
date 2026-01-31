extends Node2D

const TILE_SIZE := 32
const GRID_WIDTH := 10
const SCREEN_WIDTH := 320

enum RowType { SAFE, ROAD, RIVER }
var row_type := RowType.ROAD

var car_direction: int = 1
var car_speed: float = 50.0
var spawn_interval: float = 2.0
var spawn_timer: float = 0.0

@onready var tiles: Node2D = $Tiles
@onready var cars: Node2D = $Cars

var car_scene := preload("res://scenes/obstacles/Car.tscn")

func _ready() -> void:
	generate_tiles()
	# Spawn initial cars
	spawn_initial_cars()

func generate_tiles() -> void:
	for x in range(GRID_WIDTH):
		var tile := Sprite2D.new()
		tile.texture = preload("res://Assets/tiles.png")
		tile.region_enabled = true
		tile.region_rect = Rect2(0, 32, 32, 32)  # Road/dark tile
		tile.position = Vector2(x * TILE_SIZE + TILE_SIZE / 2, TILE_SIZE / 2)
		tiles.add_child(tile)

func spawn_initial_cars() -> void:
	# Spawn 2-3 cars at random positions
	var num_cars := randi_range(2, 3)
	for i in range(num_cars):
		var car := car_scene.instantiate()
		car.direction = car_direction
		car.speed = car_speed
		car.position = Vector2(randf_range(0, SCREEN_WIDTH), TILE_SIZE / 2)
		cars.add_child(car)

func _process(delta: float) -> void:
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_car()

	# Remove cars that are off screen
	for car in cars.get_children():
		if car_direction > 0 and car.position.x > SCREEN_WIDTH + 50:
			car.queue_free()
		elif car_direction < 0 and car.position.x < -50:
			car.queue_free()

func spawn_car() -> void:
	var car := car_scene.instantiate()
	car.direction = car_direction
	car.speed = car_speed
	if car_direction > 0:
		car.position = Vector2(-30, TILE_SIZE / 2)
	else:
		car.position = Vector2(SCREEN_WIDTH + 30, TILE_SIZE / 2)
	cars.add_child(car)

func setup(direction: int, speed: float, interval: float) -> void:
	car_direction = direction
	car_speed = speed
	spawn_interval = interval

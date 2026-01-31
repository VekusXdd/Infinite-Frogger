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
var allow_trucks := false

@onready var tiles: Node2D = $Tiles
@onready var cars: Node2D = $Cars

var car_scene := preload("res://scenes/obstacles/Car.tscn")
var truck_scene := preload("res://scenes/obstacles/Truck.tscn")

func _ready() -> void:
	generate_tiles()
	spawn_initial_cars()

func generate_tiles() -> void:
	for x in range(GRID_WIDTH):
		var tile := Sprite2D.new()
		tile.texture = preload("res://Assets/tiles.png")
		tile.region_enabled = true
		tile.region_rect = Rect2(0, 32, 32, 32)
		tile.position = Vector2(x * TILE_SIZE + TILE_SIZE / 2, TILE_SIZE / 2)
		tiles.add_child(tile)

func spawn_initial_cars() -> void:
	var num_cars := randi_range(2, 3)
	for i in range(num_cars):
		var vehicle := create_random_vehicle()
		vehicle.position = Vector2(randf_range(0, SCREEN_WIDTH), TILE_SIZE / 2)
		cars.add_child(vehicle)

func create_random_vehicle() -> Area2D:
	var vehicle: Area2D
	if allow_trucks and randf() < 0.3:  # 30% trucks when allowed
		vehicle = truck_scene.instantiate()
	else:
		vehicle = car_scene.instantiate()

	vehicle.direction = car_direction
	vehicle.speed = car_speed
	return vehicle

func _process(delta: float) -> void:
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_vehicle()

	for car in cars.get_children():
		if car_direction > 0 and car.position.x > SCREEN_WIDTH + 60:
			car.queue_free()
		elif car_direction < 0 and car.position.x < -60:
			car.queue_free()

func spawn_vehicle() -> void:
	var vehicle := create_random_vehicle()
	if car_direction > 0:
		vehicle.position = Vector2(-40, TILE_SIZE / 2)
	else:
		vehicle.position = Vector2(SCREEN_WIDTH + 40, TILE_SIZE / 2)
	cars.add_child(vehicle)

func setup(direction: int, speed: float, interval: float, trucks: bool = false) -> void:
	car_direction = direction
	car_speed = speed
	spawn_interval = interval
	allow_trucks = trucks

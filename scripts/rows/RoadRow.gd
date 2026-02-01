extends Node2D

const TILE_SIZE := 32
const GRID_WIDTH := 10
const SCREEN_WIDTH := 320
const CAR_WIDTH := 28
const TRUCK_WIDTH := 60
const MIN_VEHICLE_GAP := 20

enum RowType { SAFE, ROAD, RIVER }
var row_type := RowType.ROAD

var car_direction: int = 1
var car_speed: float = 50.0
var spawn_interval: float = 2.0
var spawn_timer: float = 0.0
var allow_trucks := false
var bidirectional := false
var spawn_timer_reverse: float = 0.0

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
	var max_width := TRUCK_WIDTH if allow_trucks else CAR_WIDTH
	var min_spacing := max_width + MIN_VEHICLE_GAP

	var positions: Array[float] = []
	var attempts := 0
	while positions.size() < num_cars and attempts < 100:
		var pos := randf_range(max_width / 2, SCREEN_WIDTH - max_width / 2)
		var valid := true
		for existing_pos in positions:
			if abs(pos - existing_pos) < min_spacing:
				valid = false
				break
		if valid:
			positions.append(pos)
		attempts += 1

	for pos in positions:
		var dir := car_direction
		if bidirectional and randi() % 2 == 0:
			dir = -car_direction
		var vehicle := create_vehicle_with_direction(dir)
		vehicle.position = Vector2(pos, TILE_SIZE / 2)
		cars.add_child(vehicle)

func create_random_vehicle() -> Area2D:
	return create_vehicle_with_direction(car_direction)

func create_vehicle_with_direction(dir: int) -> Area2D:
	var vehicle: Area2D
	if allow_trucks and randf() < 0.3:
		vehicle = truck_scene.instantiate()
	else:
		vehicle = car_scene.instantiate()

	vehicle.direction = dir
	vehicle.speed = car_speed
	return vehicle

func _process(delta: float) -> void:
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_vehicle(car_direction)

	if bidirectional:
		spawn_timer_reverse += delta
		if spawn_timer_reverse >= spawn_interval * 1.5:
			spawn_timer_reverse = 0.0
			spawn_vehicle(-car_direction)

	for car in cars.get_children():
		var dir: int = car.direction
		if dir > 0 and car.position.x > SCREEN_WIDTH + 60:
			car.queue_free()
		elif dir < 0 and car.position.x < -60:
			car.queue_free()

func spawn_vehicle(dir: int) -> void:
	var vehicle := create_vehicle_with_direction(dir)
	if dir > 0:
		vehicle.position = Vector2(-40, TILE_SIZE / 2)
	else:
		vehicle.position = Vector2(SCREEN_WIDTH + 40, TILE_SIZE / 2)
	cars.add_child(vehicle)

func setup(direction: int, speed: float, interval: float, trucks: bool = false, bidir: bool = false) -> void:
	car_direction = direction
	car_speed = speed
	spawn_interval = interval
	allow_trucks = trucks
	bidirectional = bidir

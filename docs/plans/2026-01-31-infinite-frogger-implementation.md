# Infinite Frogger Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build an endless Frogger game with auto-scrolling, procedural terrain generation, and instant-restart gameplay.

**Architecture:** Tile-based 32x32 grid system. Rows are procedurally generated as Node2D scenes. The frog hops discretely between grid positions. Auto-scroll moves all rows downward at increasing speed. Area2D collision handles death and log-riding.

**Tech Stack:** Godot 4.6, GDScript, 2D sprites, Area2D collision

---

## Task 1: Create Main Scene Structure

**Files:**
- Create: `scenes/Main.tscn`
- Create: `scripts/Game.gd`

**Step 1: Create the main scene**

Create `scenes/Main.tscn`:
```
[gd_scene load_steps=2 format=3 uid="uid://main"]

[ext_resource type="Script" path="res://scripts/Game.gd" id="1_game"]

[node name="Main" type="Node2D"]
script = ExtResource("1_game")

[node name="World" type="Node2D" parent="."]

[node name="Camera2D" type="Camera2D" parent="."]
position = Vector2(160, 240)

[node name="HUD" type="CanvasLayer" parent="."]

[node name="DistanceLabel" type="Label" parent="HUD"]
offset_left = 140.0
offset_top = 10.0
offset_right = 180.0
offset_bottom = 33.0
text = "0"
horizontal_alignment = 1

[node name="HighScoreLabel" type="Label" parent="HUD"]
offset_left = 120.0
offset_top = 35.0
offset_right = 200.0
offset_bottom = 58.0
text = "Best: 0"
horizontal_alignment = 1
```

**Step 2: Create the Game script**

Create `scripts/Game.gd`:
```gdscript
extends Node2D

enum GameState { TITLE, PLAYING, DEAD }

const TILE_SIZE := 32
const GRID_WIDTH := 10  # 320px wide
const GRID_HEIGHT := 15  # 480px tall

var state: GameState = GameState.TITLE
var distance: int = 0
var high_score: int = 0
var scroll_speed: float = 30.0

@onready var world: Node2D = $World
@onready var distance_label: Label = $HUD/DistanceLabel
@onready var high_score_label: Label = $HUD/HighScoreLabel

func _ready() -> void:
	distance_label.text = "0"
	high_score_label.text = "Best: 0"

func _process(delta: float) -> void:
	if state == GameState.TITLE:
		if Input.is_action_just_pressed("ui_accept"):
			start_game()

func start_game() -> void:
	state = GameState.PLAYING
	distance = 0
	update_hud()

func update_hud() -> void:
	distance_label.text = str(distance)
	high_score_label.text = "Best: " + str(high_score)
```

**Step 3: Set Main.tscn as main scene**

Edit `project.godot` to add:
```
run/main_scene="res://scenes/Main.tscn"
```

**Step 4: Create directories and verify**

Run: Open Godot editor, verify scene loads without errors.
Expected: Empty window with "0" and "Best: 0" labels at top.

**Step 5: Commit**

```bash
git add scenes/ scripts/ project.godot
git commit -m "feat: add main scene with game state and HUD"
```

---

## Task 2: Create Frog Character

**Files:**
- Create: `scenes/Frog.tscn`
- Create: `scripts/Frog.gd`

**Step 1: Create Frog scene**

Create `scenes/Frog.tscn`:
```
[gd_scene load_steps=3 format=3 uid="uid://frog"]

[ext_resource type="Texture2D" path="res://Assets/Frog.png" id="1_texture"]
[ext_resource type="Script" path="res://scripts/Frog.gd" id="2_script"]

[node name="Frog" type="Area2D"]
script = ExtResource("2_script")

[node name="Sprite2D" type="Sprite2D" parent="."]
texture = ExtResource("1_texture")
hframes = 8
frame = 0

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("RectangleShape2D_frog")

[sub_resource type="RectangleShape2D" id="RectangleShape2D_frog"]
size = Vector2(24, 24)
```

**Step 2: Create Frog script with grid movement**

Create `scripts/Frog.gd`:
```gdscript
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
```

**Step 3: Add Frog instance to Main scene**

Edit `scenes/Main.tscn` to add Frog as child of World node (after World node):
```
[ext_resource type="PackedScene" path="res://scenes/Frog.tscn" id="2_frog"]

[node name="Frog" parent="World" instance=ExtResource("2_frog")]
```

**Step 4: Verify frog movement**

Run: Press F5 in Godot editor.
Expected: Green frog visible, arrow keys move it in grid steps, cannot move off left/right edges.

**Step 5: Commit**

```bash
git add scenes/Frog.tscn scripts/Frog.gd scenes/Main.tscn
git commit -m "feat: add frog with grid-based hop movement"
```

---

## Task 3: Create Safe Row (Grass)

**Files:**
- Create: `scenes/rows/SafeRow.tscn`
- Create: `scripts/rows/SafeRow.gd`

**Step 1: Create SafeRow scene**

Create `scenes/rows/SafeRow.tscn`:
```
[gd_scene load_steps=3 format=3 uid="uid://saferow"]

[ext_resource type="Texture2D" path="res://Assets/tiles.png" id="1_tiles"]
[ext_resource type="Script" path="res://scripts/rows/SafeRow.gd" id="2_script"]

[node name="SafeRow" type="Node2D"]
script = ExtResource("2_script")

[node name="Tiles" type="Node2D" parent="."]
```

**Step 2: Create SafeRow script**

Create `scripts/rows/SafeRow.gd`:
```gdscript
extends Node2D

const TILE_SIZE := 32
const GRID_WIDTH := 10

enum RowType { SAFE, ROAD, RIVER }
var row_type := RowType.SAFE

@onready var tiles: Node2D = $Tiles

func _ready() -> void:
	generate_tiles()

func generate_tiles() -> void:
	for x in range(GRID_WIDTH):
		var tile := Sprite2D.new()
		tile.texture = preload("res://Assets/tiles.png")
		tile.region_enabled = true
		tile.region_rect = Rect2(32, 0, 32, 32)  # Green grass tile
		tile.position = Vector2(x * TILE_SIZE + TILE_SIZE / 2, TILE_SIZE / 2)
		tiles.add_child(tile)
```

**Step 3: Test SafeRow instantiation**

Add temporary test code in Game.gd `_ready()`:
```gdscript
func _ready() -> void:
	distance_label.text = "0"
	high_score_label.text = "Best: 0"

	# Test: spawn a safe row
	var safe_row_scene := preload("res://scenes/rows/SafeRow.tscn")
	var row := safe_row_scene.instantiate()
	row.position.y = 10 * TILE_SIZE
	world.add_child(row)
```

**Step 4: Verify grass row renders**

Run: Press F5.
Expected: Row of green grass tiles visible on screen.

**Step 5: Remove test code and commit**

Remove the test code from `_ready()`, then:
```bash
git add scenes/rows/ scripts/rows/
git commit -m "feat: add SafeRow grass terrain"
```

---

## Task 4: Create Road Row with Cars

**Files:**
- Create: `scenes/rows/RoadRow.tscn`
- Create: `scripts/rows/RoadRow.gd`
- Create: `scenes/obstacles/Car.tscn`
- Create: `scripts/obstacles/Car.gd`

**Step 1: Create Car scene**

Create `scenes/obstacles/Car.tscn`:
```
[gd_scene load_steps=3 format=3 uid="uid://car"]

[ext_resource type="Texture2D" path="res://Assets/cars.png" id="1_texture"]
[ext_resource type="Script" path="res://scripts/obstacles/Car.gd" id="2_script"]

[node name="Car" type="Area2D"]
collision_layer = 2
collision_mask = 1
script = ExtResource("2_script")

[node name="Sprite2D" type="Sprite2D" parent="."]
texture = ExtResource("1_texture")
hframes = 2
vframes = 2
frame = 0

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("RectangleShape2D_car")

[sub_resource type="RectangleShape2D" id="RectangleShape2D_car"]
size = Vector2(28, 24)
```

**Step 2: Create Car script**

Create `scripts/obstacles/Car.gd`:
```gdscript
extends Area2D

var speed: float = 50.0
var direction: int = 1  # 1 = right, -1 = left

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	# Pick random car color (0-3)
	sprite.frame = randi() % 4

	# Flip sprite based on direction
	sprite.flip_h = direction < 0

func _process(delta: float) -> void:
	position.x += speed * direction * delta

func set_direction(dir: int) -> void:
	direction = dir
	if sprite:
		sprite.flip_h = direction < 0
```

**Step 3: Create RoadRow scene**

Create `scenes/rows/RoadRow.tscn`:
```
[gd_scene load_steps=3 format=3 uid="uid://roadrow"]

[ext_resource type="Texture2D" path="res://Assets/tiles.png" id="1_tiles"]
[ext_resource type="Script" path="res://scripts/rows/RoadRow.gd" id="2_script"]

[node name="RoadRow" type="Node2D"]
script = ExtResource("2_script")

[node name="Tiles" type="Node2D" parent="."]
[node name="Cars" type="Node2D" parent="."]
```

**Step 4: Create RoadRow script**

Create `scripts/rows/RoadRow.gd`:
```gdscript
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
		tile.region_rect = Rect2(0, 32, 32, 32)  # Road/dark tile (use water tile as road for now)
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
```

**Step 5: Test road row**

Add temporary test in Game.gd `_ready()`:
```gdscript
var road_row_scene := preload("res://scenes/rows/RoadRow.tscn")
var road := road_row_scene.instantiate()
road.position.y = 8 * TILE_SIZE
road.setup(1, 60.0, 1.5)
world.add_child(road)
```

**Step 6: Verify cars move**

Run: Press F5.
Expected: Road row with cars moving across screen, new cars spawn periodically.

**Step 7: Remove test code and commit**

```bash
git add scenes/rows/RoadRow.tscn scripts/rows/RoadRow.gd scenes/obstacles/ scripts/obstacles/
git commit -m "feat: add RoadRow with moving cars"
```

---

## Task 5: Implement Car Collision (Death)

**Files:**
- Modify: `scripts/Frog.gd`
- Modify: `scripts/Game.gd`

**Step 1: Set up collision layers in project settings**

Edit `project.godot` to add input actions and physics layers:
```
[input]

move_up={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":87,"key_label":0,"unicode":119,"location":0,"echo":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194320,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
move_down={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":83,"key_label":0,"unicode":115,"location":0,"echo":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194322,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
move_left={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":65,"key_label":0,"unicode":97,"location":0,"echo":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194319,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
move_right={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":68,"key_label":0,"unicode":100,"location":0,"echo":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194321,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}

[layer_names]

2d_physics/layer_1="frog"
2d_physics/layer_2="deadly"
2d_physics/layer_3="platform"
```

**Step 2: Update Frog.gd with collision detection**

Modify `scripts/Frog.gd` to add collision handling:
```gdscript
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

	# Check collision layer
	if area.collision_layer & 2:  # deadly layer
		die()
	elif area.collision_layer & 4:  # platform layer
		on_platform = area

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
```

**Step 3: Update Frog.tscn collision settings**

Edit `scenes/Frog.tscn` to set collision layers:
```
[node name="Frog" type="Area2D"]
collision_layer = 1
collision_mask = 6
script = ExtResource("2_script")
```

**Step 4: Connect frog signals in Game.gd**

Modify `scripts/Game.gd`:
```gdscript
extends Node2D

enum GameState { TITLE, PLAYING, DEAD }

const TILE_SIZE := 32
const GRID_WIDTH := 10
const GRID_HEIGHT := 15

var state: GameState = GameState.TITLE
var distance: int = 0
var high_score: int = 0
var scroll_speed: float = 30.0

@onready var world: Node2D = $World
@onready var frog: Area2D = $World/Frog
@onready var distance_label: Label = $HUD/DistanceLabel
@onready var high_score_label: Label = $HUD/HighScoreLabel

func _ready() -> void:
	update_hud()
	frog.died.connect(_on_frog_died)
	frog.moved_up.connect(_on_frog_moved_up)

func _process(delta: float) -> void:
	match state:
		GameState.TITLE:
			if Input.is_action_just_pressed("ui_accept"):
				start_game()
		GameState.PLAYING:
			pass
		GameState.DEAD:
			if Input.is_action_just_pressed("ui_accept"):
				restart_game()

func start_game() -> void:
	state = GameState.PLAYING
	distance = 0
	update_hud()

func restart_game() -> void:
	frog.reset()
	distance = 0
	state = GameState.PLAYING
	update_hud()

func _on_frog_died() -> void:
	state = GameState.DEAD
	if distance > high_score:
		high_score = distance
	update_hud()

func _on_frog_moved_up() -> void:
	distance += 1
	update_hud()

func update_hud() -> void:
	distance_label.text = str(distance)
	high_score_label.text = "Best: " + str(high_score)
```

**Step 5: Verify collision**

Run: Press F5, move frog into car.
Expected: Frog dies on contact, score updates, press Enter to restart.

**Step 6: Commit**

```bash
git add scripts/Frog.gd scripts/Game.gd scenes/Frog.tscn project.godot
git commit -m "feat: add car collision and death handling"
```

---

## Task 6: Create River Row with Logs

**Files:**
- Create: `scenes/rows/RiverRow.tscn`
- Create: `scripts/rows/RiverRow.gd`
- Create: `scenes/obstacles/Log.tscn`
- Create: `scripts/obstacles/Log.gd`

**Step 1: Create Log scene**

Create `scenes/obstacles/Log.tscn`:
```
[gd_scene load_steps=3 format=3 uid="uid://log"]

[ext_resource type="Texture2D" path="res://Assets/log.png" id="1_texture"]
[ext_resource type="Script" path="res://scripts/obstacles/Log.gd" id="2_script"]

[node name="Log" type="Node2D"]
script = ExtResource("2_script")

[node name="Sprite2D" type="Sprite2D" parent="."]
texture = ExtResource("1_texture")

[node name="Platform" type="Area2D" parent="."]
collision_layer = 4
collision_mask = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="Platform"]
shape = SubResource("RectangleShape2D_log")

[sub_resource type="RectangleShape2D" id="RectangleShape2D_log"]
size = Vector2(64, 24)
```

**Step 2: Create Log script**

Create `scripts/obstacles/Log.gd`:
```gdscript
extends Node2D

var speed: float = 40.0
var direction: int = 1

func _process(delta: float) -> void:
	position.x += speed * direction * delta

func set_direction(dir: int) -> void:
	direction = dir
```

**Step 3: Create RiverRow scene**

Create `scenes/rows/RiverRow.tscn`:
```
[gd_scene load_steps=3 format=3 uid="uid://riverrow"]

[ext_resource type="Texture2D" path="res://Assets/tiles.png" id="1_tiles"]
[ext_resource type="Script" path="res://scripts/rows/RiverRow.gd" id="2_script"]

[node name="RiverRow" type="Node2D"]
script = ExtResource("2_script")

[node name="Tiles" type="Node2D" parent="."]
[node name="Platforms" type="Node2D" parent="."]
[node name="WaterZone" type="Area2D" parent="."]
collision_layer = 2
collision_mask = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="WaterZone"]
position = Vector2(160, 16)
shape = SubResource("RectangleShape2D_water")

[sub_resource type="RectangleShape2D" id="RectangleShape2D_water"]
size = Vector2(320, 32)
```

**Step 4: Create RiverRow script**

Create `scripts/rows/RiverRow.gd`:
```gdscript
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
```

**Step 5: Update Frog.gd to track platform riding properly**

The frog needs to properly check if it's on a log when entering water. Update the `_on_area_entered` in `scripts/Frog.gd`:
```gdscript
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
```

**Step 6: Verify river mechanics**

Run: Test log riding - frog should drift with log, die if landing in water without log.

**Step 7: Commit**

```bash
git add scenes/rows/RiverRow.tscn scripts/rows/RiverRow.gd scenes/obstacles/Log.tscn scripts/obstacles/Log.gd scripts/Frog.gd
git commit -m "feat: add RiverRow with logs and water death"
```

---

## Task 7: Create World Generator

**Files:**
- Create: `scripts/WorldGenerator.gd`
- Modify: `scenes/Main.tscn`
- Modify: `scripts/Game.gd`

**Step 1: Create WorldGenerator script**

Create `scripts/WorldGenerator.gd`:
```gdscript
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
			row.setup(dir, speed, interval)
		"river":
			row = river_row_scene.instantiate()
			var dir := 1 if randi() % 2 == 0 else -1
			var speed := randf_range(30.0, 60.0) + current_distance * 0.03
			var interval := randf_range(2.0, 3.0) - current_distance * 0.001
			interval = max(interval, 1.0)
			row.setup(dir, speed, interval)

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

	# Spawn new rows at top
	while next_row_y + (rows.size() * TILE_SIZE) > -BUFFER_ROWS * TILE_SIZE:
		spawn_next_row()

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
```

**Step 2: Update Main.tscn to include WorldGenerator**

Edit `scenes/Main.tscn` to add WorldGenerator node and reorganize:
```
[node name="WorldGenerator" type="Node2D" parent="World"]
script = ExtResource("3_worldgen")
```

Add the external resource:
```
[ext_resource type="Script" path="res://scripts/WorldGenerator.gd" id="3_worldgen"]
```

Move Frog to be a sibling of WorldGenerator (not child), so it renders on top.

**Step 3: Update Game.gd to use WorldGenerator**

Modify `scripts/Game.gd`:
```gdscript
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

func _ready() -> void:
	update_hud()
	frog.died.connect(_on_frog_died)
	frog.moved_up.connect(_on_frog_moved_up)

func _process(delta: float) -> void:
	match state:
		GameState.TITLE:
			if Input.is_action_just_pressed("ui_accept"):
				start_game()
		GameState.PLAYING:
			# Auto-scroll
			world_generator.update_scroll(delta, scroll_speed)

			# Move frog down with scroll (in world space)
			frog.position.y += scroll_speed * delta

			# Check if frog pushed off bottom
			if frog.position.y > 480:
				frog.die()

			# Update scroll speed based on distance
			scroll_speed = base_scroll_speed + distance * 0.1
			scroll_speed = min(scroll_speed, 120.0)  # Cap max speed

		GameState.DEAD:
			if Input.is_action_just_pressed("ui_accept"):
				restart_game()

func start_game() -> void:
	state = GameState.PLAYING
	distance = 0
	scroll_speed = base_scroll_speed
	update_hud()

func restart_game() -> void:
	world_generator.reset()
	frog.reset()
	distance = 0
	scroll_speed = base_scroll_speed
	state = GameState.PLAYING
	update_hud()

func _on_frog_died() -> void:
	state = GameState.DEAD
	if distance > high_score:
		high_score = distance
	update_hud()

func _on_frog_moved_up() -> void:
	distance += 1
	world_generator.set_distance(distance)
	update_hud()

func update_hud() -> void:
	distance_label.text = str(distance)
	high_score_label.text = "Best: " + str(high_score)
```

**Step 4: Verify procedural generation**

Run: Press F5, game should show procedurally generated terrain scrolling down.

**Step 5: Commit**

```bash
git add scripts/WorldGenerator.gd scenes/Main.tscn scripts/Game.gd
git commit -m "feat: add WorldGenerator with procedural terrain and auto-scroll"
```

---

## Task 8: Add Lilypad Platform

**Files:**
- Create: `scenes/obstacles/Lilypad.tscn`
- Create: `scripts/obstacles/Lilypad.gd`
- Modify: `scripts/rows/RiverRow.gd`

**Step 1: Create Lilypad scene**

Create `scenes/obstacles/Lilypad.tscn`:
```
[gd_scene load_steps=3 format=3 uid="uid://lilypad"]

[ext_resource type="Texture2D" path="res://Assets/lilypad.png" id="1_texture"]
[ext_resource type="Script" path="res://scripts/obstacles/Lilypad.gd" id="2_script"]

[node name="Lilypad" type="Node2D"]
script = ExtResource("2_script")

[node name="Sprite2D" type="Sprite2D" parent="."]
texture = ExtResource("1_texture")

[node name="Platform" type="Area2D" parent="."]
collision_layer = 4
collision_mask = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="Platform"]
shape = SubResource("RectangleShape2D_lily")

[sub_resource type="RectangleShape2D" id="RectangleShape2D_lily"]
size = Vector2(28, 28)
```

**Step 2: Create Lilypad script**

Create `scripts/obstacles/Lilypad.gd`:
```gdscript
extends Node2D

var speed: float = 40.0
var direction: int = 1

func _process(delta: float) -> void:
	position.x += speed * direction * delta
```

**Step 3: Update RiverRow to spawn lilypads**

Modify `scripts/rows/RiverRow.gd` to randomly spawn logs or lilypads:
```gdscript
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
var lilypad_scene := preload("res://scenes/obstacles/Lilypad.tscn")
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
	if randf() < 0.7:  # 70% logs, 30% lilypads
		platform = log_scene.instantiate()
	else:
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

func setup(direction: int, speed: float, interval: float) -> void:
	platform_direction = direction
	platform_speed = speed
	spawn_interval = interval
```

**Step 4: Verify lilypads work**

Run: Press F5, observe mix of logs and lilypads in river rows.

**Step 5: Commit**

```bash
git add scenes/obstacles/Lilypad.tscn scripts/obstacles/Lilypad.gd scripts/rows/RiverRow.gd
git commit -m "feat: add lilypad platforms to river rows"
```

---

## Task 9: Add Death Overlay UI

**Files:**
- Modify: `scenes/Main.tscn`
- Modify: `scripts/Game.gd`

**Step 1: Add DeathOverlay to Main.tscn**

Add to `scenes/Main.tscn`:
```
[node name="DeathOverlay" type="CanvasLayer" parent="."]
visible = false

[node name="ColorRect" type="ColorRect" parent="DeathOverlay"]
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
color = Color(0, 0, 0, 0.5)

[node name="ScoreLabel" type="Label" parent="DeathOverlay"]
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -50.0
offset_top = -40.0
offset_right = 50.0
offset_bottom = -10.0
text = "0"
horizontal_alignment = 1
vertical_alignment = 1

[node name="NewBestLabel" type="Label" parent="DeathOverlay"]
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -50.0
offset_top = -10.0
offset_right = 50.0
offset_bottom = 20.0
text = "NEW BEST!"
horizontal_alignment = 1
visible = false

[node name="RetryLabel" type="Label" parent="DeathOverlay"]
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -60.0
offset_top = 30.0
offset_right = 60.0
offset_bottom = 60.0
text = "Press ENTER to retry"
horizontal_alignment = 1
```

**Step 2: Update Game.gd to show/hide death overlay**

Modify `scripts/Game.gd`:
```gdscript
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

func _ready() -> void:
	update_hud()
	death_overlay.visible = false
	frog.died.connect(_on_frog_died)
	frog.moved_up.connect(_on_frog_moved_up)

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
```

**Step 3: Verify death overlay**

Run: Die, see overlay with score and "NEW BEST!" if applicable.

**Step 4: Commit**

```bash
git add scenes/Main.tscn scripts/Game.gd
git commit -m "feat: add death overlay with score display"
```

---

## Task 10: Add Title Screen

**Files:**
- Modify: `scenes/Main.tscn`
- Modify: `scripts/Game.gd`

**Step 1: Add TitleOverlay to Main.tscn**

Add to `scenes/Main.tscn`:
```
[node name="TitleOverlay" type="CanvasLayer" parent="."]

[node name="ColorRect" type="ColorRect" parent="TitleOverlay"]
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
color = Color(0.2, 0.4, 0.2, 1.0)

[node name="TitleLabel" type="Label" parent="TitleOverlay"]
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -80.0
offset_top = -60.0
offset_right = 80.0
offset_bottom = -20.0
text = "INFINITE FROGGER"
horizontal_alignment = 1
vertical_alignment = 1

[node name="StartLabel" type="Label" parent="TitleOverlay"]
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -60.0
offset_top = 20.0
offset_right = 60.0
offset_bottom = 50.0
text = "Press ENTER to start"
horizontal_alignment = 1

[node name="HighScoreLabel" type="Label" parent="TitleOverlay"]
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -40.0
offset_top = 60.0
offset_right = 40.0
offset_bottom = 90.0
text = "Best: 0"
horizontal_alignment = 1
```

**Step 2: Update Game.gd for title screen**

Modify `scripts/Game.gd`:
```gdscript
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
```

**Step 3: Verify title screen**

Run: Game starts with title, Enter starts game, game elements appear.

**Step 4: Commit**

```bash
git add scenes/Main.tscn scripts/Game.gd
git commit -m "feat: add title screen overlay"
```

---

## Task 11: Save High Score Persistence

**Files:**
- Modify: `scripts/Game.gd`

**Step 1: Add save/load functions to Game.gd**

Add to `scripts/Game.gd`:
```gdscript
const SAVE_PATH := "user://highscore.save"

func _ready() -> void:
	load_high_score()
	update_hud()
	death_overlay.visible = false
	title_overlay.visible = true
	frog.died.connect(_on_frog_died)
	frog.moved_up.connect(_on_frog_moved_up)
	world.visible = false
	$HUD.visible = false

func load_high_score() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			high_score = file.get_32()
			file.close()

func save_high_score() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_32(high_score)
		file.close()

func _on_frog_died() -> void:
	state = GameState.DEAD
	var is_new_best := distance > high_score
	if is_new_best:
		high_score = distance
		save_high_score()

	death_score_label.text = str(distance)
	new_best_label.visible = is_new_best
	death_overlay.visible = true
	update_hud()
```

**Step 2: Verify persistence**

Run: Set high score, close game, reopen, high score should persist.

**Step 3: Commit**

```bash
git add scripts/Game.gd
git commit -m "feat: add high score persistence"
```

---

## Task 12: Add Crocodile (500m Milestone)

**Files:**
- Create: `scenes/obstacles/Crocodile.tscn`
- Create: `scripts/obstacles/Crocodile.gd`
- Modify: `scripts/rows/RiverRow.gd`
- Modify: `scripts/WorldGenerator.gd`

**Step 1: Create Crocodile scene**

Create `scenes/obstacles/Crocodile.tscn`:
```
[gd_scene load_steps=3 format=3 uid="uid://crocodile"]

[ext_resource type="Texture2D" path="res://Assets/croc.png" id="1_texture"]
[ext_resource type="Script" path="res://scripts/obstacles/Crocodile.gd" id="2_script"]

[node name="Crocodile" type="Node2D"]
script = ExtResource("2_script")

[node name="Sprite2D" type="Sprite2D" parent="."]
texture = ExtResource("1_texture")
hframes = 2
frame = 0

[node name="Platform" type="Area2D" parent="."]
collision_layer = 4
collision_mask = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="Platform"]
shape = SubResource("RectangleShape2D_croc")

[node name="DeathZone" type="Area2D" parent="."]
collision_layer = 2
collision_mask = 1
visible = false

[node name="CollisionShape2D" type="CollisionShape2D" parent="DeathZone"]
shape = SubResource("RectangleShape2D_croc")

[sub_resource type="RectangleShape2D" id="RectangleShape2D_croc"]
size = Vector2(56, 24)
```

**Step 2: Create Crocodile script**

Create `scripts/obstacles/Crocodile.gd`:
```gdscript
extends Node2D

var speed: float = 40.0
var direction: int = 1
var is_submerged := false
var submerge_timer: float = 0.0
var submerge_interval: float = 3.0
var submerge_duration: float = 1.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var platform: Area2D = $Platform
@onready var death_zone: Area2D = $DeathZone

func _ready() -> void:
	submerge_timer = randf_range(1.0, submerge_interval)

func _process(delta: float) -> void:
	position.x += speed * direction * delta

	submerge_timer -= delta
	if submerge_timer <= 0:
		if is_submerged:
			emerge()
		else:
			submerge()

func submerge() -> void:
	is_submerged = true
	sprite.frame = 1
	platform.collision_layer = 0  # Disable platform
	death_zone.visible = true  # Enable death zone
	submerge_timer = submerge_duration

func emerge() -> void:
	is_submerged = false
	sprite.frame = 0
	platform.collision_layer = 4  # Enable platform
	death_zone.visible = false  # Disable death zone
	submerge_timer = randf_range(2.0, submerge_interval)
```

**Step 3: Update RiverRow to conditionally spawn crocodiles**

Modify `scripts/rows/RiverRow.gd`:
```gdscript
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
```

**Step 4: Update WorldGenerator for crocodile milestone**

Modify `scripts/WorldGenerator.gd` to pass crocodile flag at 500m:
```gdscript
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
			row.setup(dir, speed, interval)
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
```

**Step 5: Verify crocodiles**

Run: Play until 500+ distance, crocodiles should appear and submerge periodically.

**Step 6: Commit**

```bash
git add scenes/obstacles/Crocodile.tscn scripts/obstacles/Crocodile.gd scripts/rows/RiverRow.gd scripts/WorldGenerator.gd
git commit -m "feat: add crocodile with submerge mechanic at 500m milestone"
```

---

## Task 13: Add Truck (750m Milestone)

**Files:**
- Create: `scenes/obstacles/Truck.tscn`
- Create: `scripts/obstacles/Truck.gd`
- Modify: `scripts/rows/RoadRow.gd`
- Modify: `scripts/WorldGenerator.gd`

**Step 1: Create Truck scene**

Create `scenes/obstacles/Truck.tscn`:
```
[gd_scene load_steps=3 format=3 uid="uid://truck"]

[ext_resource type="Texture2D" path="res://Assets/cars.png" id="1_texture"]
[ext_resource type="Script" path="res://scripts/obstacles/Truck.gd" id="2_script"]

[node name="Truck" type="Area2D"]
collision_layer = 2
collision_mask = 1
script = ExtResource("2_script")

[node name="Sprite1" type="Sprite2D" parent="."]
position = Vector2(-16, 0)
texture = ExtResource("1_texture")
hframes = 2
vframes = 2
frame = 0

[node name="Sprite2" type="Sprite2D" parent="."]
position = Vector2(16, 0)
texture = ExtResource("1_texture")
hframes = 2
vframes = 2
frame = 0

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("RectangleShape2D_truck")

[sub_resource type="RectangleShape2D" id="RectangleShape2D_truck"]
size = Vector2(60, 24)
```

**Step 2: Create Truck script**

Create `scripts/obstacles/Truck.gd`:
```gdscript
extends Area2D

var speed: float = 40.0
var direction: int = 1

@onready var sprite1: Sprite2D = $Sprite1
@onready var sprite2: Sprite2D = $Sprite2

func _ready() -> void:
	var color := randi() % 4
	sprite1.frame = color
	sprite2.frame = color

	sprite1.flip_h = direction < 0
	sprite2.flip_h = direction < 0

func _process(delta: float) -> void:
	position.x += speed * direction * delta

func set_direction(dir: int) -> void:
	direction = dir
	if sprite1 and sprite2:
		sprite1.flip_h = direction < 0
		sprite2.flip_h = direction < 0
```

**Step 3: Update RoadRow to conditionally spawn trucks**

Modify `scripts/rows/RoadRow.gd`:
```gdscript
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
```

**Step 4: Update WorldGenerator for truck milestone**

Modify `scripts/WorldGenerator.gd`:
```gdscript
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
			row.setup(dir, speed, interval, allow_trucks)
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
```

**Step 5: Verify trucks**

Run: Play until 750+ distance, trucks should appear.

**Step 6: Commit**

```bash
git add scenes/obstacles/Truck.tscn scripts/obstacles/Truck.gd scripts/rows/RoadRow.gd scripts/WorldGenerator.gd
git commit -m "feat: add truck obstacle at 750m milestone"
```

---

## Task 14: Add Bidirectional Traffic (300m Milestone)

**Files:**
- Modify: `scripts/rows/RoadRow.gd`
- Modify: `scripts/WorldGenerator.gd`

**Step 1: Update RoadRow for bidirectional traffic**

Modify `scripts/rows/RoadRow.gd` to support two directions:
```gdscript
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
	for i in range(num_cars):
		var dir := car_direction
		if bidirectional and randi() % 2 == 0:
			dir = -car_direction
		var vehicle := create_vehicle_with_direction(dir)
		vehicle.position = Vector2(randf_range(0, SCREEN_WIDTH), TILE_SIZE / 2)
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
```

**Step 2: Update WorldGenerator for bidirectional milestone**

Modify `scripts/WorldGenerator.gd`:
```gdscript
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
```

**Step 3: Verify bidirectional traffic**

Run: Play until 300+ distance, cars should move in both directions.

**Step 4: Commit**

```bash
git add scripts/rows/RoadRow.gd scripts/WorldGenerator.gd
git commit -m "feat: add bidirectional traffic at 300m milestone"
```

---

## Task 15: Add Touch/Swipe Input

**Files:**
- Modify: `scripts/Frog.gd`

**Step 1: Update Frog.gd with swipe detection**

Modify `scripts/Frog.gd`:
```gdscript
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
		var swipe := event.position - touch_start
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
	if direction == Vector2i(0, -1):
		sprite.frame = 0
	elif direction == Vector2i(0, 1):
		sprite.frame = 4
	elif direction == Vector2i(-1, 0):
		sprite.frame = 6
	elif direction == Vector2i(1, 0):
		sprite.frame = 2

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
	on_platform = null
	snap_to_grid()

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
```

**Step 2: Verify swipe works**

Run: Test on touch device or use Godot's touch emulation.

**Step 3: Commit**

```bash
git add scripts/Frog.gd
git commit -m "feat: add touch swipe input support"
```

---

## Task 16: Polish and Final Testing

**Files:**
- Modify: `project.godot` (window size)
- Verify all systems work together

**Step 1: Set proper window size**

Edit `project.godot`:
```
[display]

window/size/viewport_width=320
window/size/viewport_height=480
window/stretch/mode="canvas_items"
```

**Step 2: Full playtest checklist**

Run through complete game:
- [ ] Title screen displays, Enter starts game
- [ ] Frog moves with WASD/arrows
- [ ] Score increases when moving up
- [ ] Auto-scroll increases with distance
- [ ] Cars kill frog on contact
- [ ] Water kills frog when not on platform
- [ ] Logs carry frog sideways
- [ ] Lilypads work as platforms
- [ ] Death overlay shows score
- [ ] "NEW BEST!" shows when appropriate
- [ ] High score persists after restart
- [ ] 300m: bidirectional traffic appears
- [ ] 500m: crocodiles appear and submerge
- [ ] 750m: trucks appear

**Step 3: Final commit**

```bash
git add project.godot
git commit -m "chore: set viewport size and complete initial implementation"
```

---

## Summary

| Task | Description |
|------|-------------|
| 1 | Main scene structure with HUD |
| 2 | Frog character with grid movement |
| 3 | Safe row (grass terrain) |
| 4 | Road row with cars |
| 5 | Car collision and death |
| 6 | River row with logs |
| 7 | World generator with auto-scroll |
| 8 | Lilypad platforms |
| 9 | Death overlay UI |
| 10 | Title screen |
| 11 | High score persistence |
| 12 | Crocodile (500m milestone) |
| 13 | Truck (750m milestone) |
| 14 | Bidirectional traffic (300m milestone) |
| 15 | Touch/swipe input |
| 16 | Polish and testing |

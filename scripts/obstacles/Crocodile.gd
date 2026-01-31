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

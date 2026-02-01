extends Area2D

var speed: float = 50.0
var direction: int = 1  # 1 = right, -1 = left

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	# Pick random car color (0-3)
	sprite.frame = randi() % 4

	# Flip sprite based on direction (sprites face left by default)
	sprite.flip_h = direction > 0

func _process(delta: float) -> void:
	position.x += speed * direction * delta

func set_direction(dir: int) -> void:
	direction = dir
	if sprite:
		sprite.flip_h = direction > 0

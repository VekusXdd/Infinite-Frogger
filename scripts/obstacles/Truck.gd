extends Area2D

var speed: float = 40.0
var direction: int = 1

@onready var sprite1: Sprite2D = $Sprite1
@onready var sprite2: Sprite2D = $Sprite2

func _ready() -> void:
	var color := randi() % 4
	sprite1.frame = color
	sprite2.frame = color

	sprite1.flip_h = direction > 0
	sprite2.flip_h = direction > 0

func _process(delta: float) -> void:
	position.x += speed * direction * delta

func set_direction(dir: int) -> void:
	direction = dir
	if sprite1 and sprite2:
		sprite1.flip_h = direction > 0
		sprite2.flip_h = direction > 0

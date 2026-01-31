extends Node2D

var speed: float = 40.0
var direction: int = 1

func _process(delta: float) -> void:
	position.x += speed * direction * delta

func set_direction(dir: int) -> void:
	direction = dir

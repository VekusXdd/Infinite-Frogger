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

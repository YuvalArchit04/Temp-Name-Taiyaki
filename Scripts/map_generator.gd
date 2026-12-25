extends Node3D

@export var grid_width: int = 10
@export var grid_depth: int = 10
@export var cell_size: float = 12.0
@export var road_scene: PackedScene

@onready var roads = $Roads

var grid: Array = []

func initialize_grid():
	for i in range(grid_depth):
		var row = []
		for j in range(grid_width):
			row.append(0)
		grid.append(row)
		
func generate_roads() -> void:
	var row_index: int = randi_range(1, grid_width - 2)
	var column_index: int = randi_range(1, grid_depth - 2)
	for i in range(grid_width):
		grid[row_index][i] = 1
	for i in range(grid_depth):
		grid[i][column_index] = 1
	print(grid)

func spawn_roads():
	for i in range(grid_depth):
		for j in range(grid_width):
			if grid[i][j] == 1:
				var road_tile = road_scene.instantiate()
				roads.add_child(road_tile)
				road_tile.position = Vector3(j * 12, -0.1, i * 12)


func _ready() -> void:
	initialize_grid()
	generate_roads()
	spawn_roads()

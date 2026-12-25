extends Node3D

#region Exports
@export var grid_width: int = 10
@export var grid_depth: int = 10
@export var cell_size: float = 12.0
@export var road_scene: PackedScene
@export var player: CharacterBody3D

#endregion

@onready var roads = $Roads

#region array_vars
var grid: Array = []
var road_positions: Array[Vector3] = []
var house_candidates: Array[Dictionary] = []

#endregion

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
				road_positions.append(road_tile.global_position)

func spawn_player():
	if road_positions.is_empty() != true:
		var spawn_location: Vector3 = road_positions.pick_random()
		player.global_position = spawn_location + Vector3(0, 2, 0)

func find_house_candidates():
	house_candidates.clear()
	for i in range(grid_depth):
		for j in range(grid_width):
			#if i > 0 and i < (grid_depth - 1) and j > 0 and j < (grid_width - 1) and grid[i][j] == 0:
			if grid[i][j] == 0:
				var directions: Array[String] = []
				
				if i > 0 and grid[i-1][j] == 1:
					directions.append("above")
				if i < (grid_depth - 1) and grid[i+1][j] == 1:
					directions.append("below")
				if j > 0 and grid[i][j-1] == 1:
					directions.append("left")
				if j < (grid_width - 1) and grid[i][j+1] == 1:
					directions.append("right")
				if not directions.is_empty():
					house_candidates.append({
						"cell": Vector2i(j, i),
						"directions": directions
					})
	print(house_candidates)



func _ready() -> void:
	initialize_grid()
	generate_roads()
	find_house_candidates()
	spawn_roads()
	spawn_player()

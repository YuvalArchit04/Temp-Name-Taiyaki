extends Node3D

@onready var spawn_parcel_point: Marker3D = $SpawnPoint

@export var parcel_scene: PackedScene

var spawned_parcel: RigidBody3D = null

func spawn_parcel():
	if not is_instance_valid(spawned_parcel):
		spawned_parcel = parcel_scene.instantiate()
		get_tree().current_scene.add_child(spawned_parcel)
		spawned_parcel.global_position = spawn_parcel_point.global_position
		

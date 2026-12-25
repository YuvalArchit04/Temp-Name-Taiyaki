extends Area3D

@export var reward: int = 50

func _physics_process(_delta: float) -> void:
	var bodies = get_overlapping_bodies()
	for body in bodies:
		if body is RigidBody3D and body.is_in_group("Parcel") and body.freeze != true:
			print("Received Parcel!")
			Economy.add_money(reward)
			print("Balance: ", Economy.money)
			body.queue_free()


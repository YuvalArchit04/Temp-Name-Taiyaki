extends Area3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body is CharacterBody3D:
		body.water_enter()

func _on_body_exited(body):
	if body is CharacterBody3D:
		body.water_exit()
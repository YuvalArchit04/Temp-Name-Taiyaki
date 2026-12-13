extends CharacterBody3D

#Imports
@onready var head: Node3D = $Head
@onready var standing_collision_shape = $standing_collision_shape
@onready var crouching_collision_shape = $crouching_collision_shape
@onready var shape_cast_3D = $ShapeCast3D
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay

#Exports
@export var base_speed = 5.0
@export var current_speed = 5.0
@export var walking_speed = 5.0
@export var running_speed = 8.0
@export var crouching_speed = 3
@export var jump_velocity = 4.5
@export var wading_multiplier = 0.55
@export var water_surface_y = 0.695
@export var swim_speed = 4.0
@export var water_drag = 6.0
@export var sink_speed = 0.5
@export var sens = 0.04

#States
var walking = false
var sprinting = false
var crouching = false
var in_water = false
var is_submerged = false

#Something ig
var crouching_depth = -0.5
var lerp_speed = 15
var direction = Vector3.ZERO

#Some more stuff directly related to player
var gold_count: int = 0
var total_weight: float = 0
var total_value: int = 0

#Make it FPS like no more cursor cuz cursor bad :O
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

#Lock the cam so I dont do some granny ahh head movements
func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * sens))
		head.rotate_x(deg_to_rad(-event.relative.y * sens))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))

func water_enter():
	in_water = true

func water_exit():
	in_water = false

func _handle_water_movement(delta: float):
	standing_collision_shape.disabled = false
	crouching_collision_shape.disabled = true
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var swim_dir = head.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)
	if Input.is_action_pressed("ui_accept"):
		swim_dir.y += 1.0
	if Input.is_action_pressed("crouch"):
		swim_dir.y -= 1.0
	swim_dir = swim_dir.normalized()
	var target_velocity = swim_dir * swim_speed
	velocity = velocity.move_toward(target_velocity, water_drag * delta)
	if swim_dir == Vector3.ZERO:
		velocity.y -= sink_speed * delta
	if head.global_position.y >= water_surface_y - 0.05:
		if velocity.y > 0:
			velocity.y = 0
		if Input.is_action_just_pressed("ui_accept"):
			velocity.y = jump_velocity

func _handle_interaction():
	if Input.is_action_just_pressed("Interact") and interaction_ray.is_colliding():
		var colliding_object = interaction_ray.get_collider()
		print(colliding_object.name)
		if colliding_object.is_in_group("Collectible"):
			print("It's Collectible!!")
			total_weight += colliding_object.weight
			total_value += colliding_object.value 
			colliding_object.queue_free()
			gold_count += 1
		print(gold_count)
		print(total_value)
		print(total_weight)


#Physics is useful huh thats something
func _physics_process(delta: float):

	_handle_interaction()

	if in_water == true:
		is_submerged = head.global_position.y <= water_surface_y
	else:
		is_submerged = false


	if is_submerged:
		_handle_water_movement(delta)

	else:
			#The thing I made(Others were templates)
		if Input.is_action_pressed("crouch"):
			base_speed = crouching_speed
			head.position.y = lerp(head.position.y, 1.8 + crouching_depth, delta * lerp_speed)

			standing_collision_shape.disabled = true
			crouching_collision_shape.disabled = false	

			walking = false
			sprinting = false
			crouching = true
		elif !shape_cast_3D.is_colliding():
			head.position.y = lerp(head.position.y, 1.8, delta * lerp_speed)
			standing_collision_shape.disabled = false
			crouching_collision_shape.disabled = true
			if Input.is_action_pressed("sprint"):
				base_speed = running_speed
				walking = false
				sprinting = true
				crouching = false
			else:
				base_speed = walking_speed
				walking = true
				sprinting = false
				crouching = false
		if in_water:
			current_speed = base_speed * wading_multiplier
		else:
			current_speed = base_speed


		#Gravitational Potential Energy
		if not is_on_floor():
			velocity += get_gravity() * delta

		#Increase in y-axis
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = jump_velocity

		#Lerping movement :D
		var input_dir := Input.get_vector("left", "right", "forward", "backward")
		direction = lerp(direction,(transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(),delta*lerp_speed)
		if direction:
			velocity.x = direction.x * current_speed
			velocity.z = direction.z * current_speed
		else:
			velocity.x = move_toward(velocity.x, 0, current_speed)
			velocity.z = move_toward(velocity.z, 0, current_speed)

	#Movement Shmooment
	move_and_slide()

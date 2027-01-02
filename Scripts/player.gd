extends CharacterBody3D

#Imports
@onready var head: Node3D = $Head
@onready var cam: Camera3D = $Head/Camera3D
@onready var standing_collision_shape = $standing_collision_shape
@onready var crouching_collision_shape = $crouching_collision_shape
@onready var shape_cast_3D = $ShapeCast3D
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay
@onready var marker_box: Marker3D = $Head/Camera3D/BoxPos
@onready var van: VehicleBody3D = get_node("../Van")


#Exports
@export var base_speed = 5.0
@export var current_speed = 3.5
@export var walking_speed = 3.5
@export var running_speed = 5.5
@export var crouching_speed = 2
@export var jump_velocity = 4.5
@export var wading_multiplier = 0.55
@export var sens = 0.04
@export var throw_strength = 14

#States
var walking = false
var sprinting = false
var crouching = false
var in_water = false
var carrying_parcel = false
var is_driving = false

#Something ig
var crouching_depth = -0.5
var lerp_speed = 15
var direction = Vector3.ZERO
var spawn_location: Vector3

#Some player inv plus carrying stuff
var duck_count: int = 0
var parcel_carried: RigidBody3D = null
var vehicle_riding: VehicleBody3D = null
var reset_cooldown: float = 0.0

#Make it FPS like no more cursor cuz cursor bad :O
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

#Lock the cam so I dont do some granny ahh head movements
func _input(event):
	if is_driving:
		return
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * sens))
		head.rotate_x(deg_to_rad(-event.relative.y * sens))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))

func water_enter():
	in_water = true

func water_exit():
	in_water = false

func _handle_interaction():
	if Input.is_action_just_pressed("Interact") and interaction_ray.is_colliding():
		var colliding_object = interaction_ray.get_collider()
		print(colliding_object.name)
		if colliding_object.is_in_group("Collectible"):
			print("It's Collectible!!")
			colliding_object.queue_free()
			duck_count += 1
		elif colliding_object.is_in_group("Parcel") and parcel_carried == null:
			print("It's a Parcel")
			colliding_object.freeze = true
			colliding_object.set_deferred("disabled", true)
			parcel_carried = colliding_object
			carrying_parcel = true
			parcel_carried.add_collision_exception_with(self)
			parcel_carried.add_collision_exception_with(van)
		elif colliding_object.is_in_group("ParcelButton"):
			var parent_colliding_object = colliding_object.get_parent()
			parent_colliding_object.spawn_parcel()
		elif colliding_object.is_in_group("Left_BackDoor"):
			van.toggle_leftdoor()
		elif colliding_object.is_in_group("Right_BackDoor"):
			van.toggle_rightdoor()

	if Input.is_action_just_pressed("enter_exit"):
		var colliding_object = interaction_ray.get_collider()
		if not is_driving and colliding_object != null and colliding_object.is_in_group("Vehicle_Door"):
			van.enter_vehicle()
			standing_collision_shape.disabled = true
			crouching_collision_shape.disabled = true
			is_driving = true
			velocity = Vector3.ZERO
		elif is_driving and van.can_exit():
			van.exit_vehicle()
			standing_collision_shape.disabled = false
			global_position = van.exit_point.global_position
			is_driving = false

	if Input.is_action_just_pressed("left_click") and parcel_carried != null:
		var cam_dir = -cam.global_transform.basis.z
		parcel_carried.set_deferred("disabled", false)
		parcel_carried.freeze = false
		carrying_parcel = false
		parcel_carried.apply_central_impulse(cam_dir * throw_strength)
		parcel_carried.remove_collision_exception_with(self)
		parcel_carried.remove_collision_exception_with(van)
		parcel_carried = null
	
	if Input.is_action_just_pressed("Reset") and reset_cooldown >= 4:
		van.global_position += Vector3(0, 1, 0)
		reset_cooldown = 0.0

#Physics is useful huh thats something
func _physics_process(delta: float):

	_handle_interaction()

	reset_cooldown += delta

	if is_driving:
		return

	if global_position.y < -20:
		global_position = spawn_location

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

	if carrying_parcel:
		parcel_carried.global_position = parcel_carried.global_position.lerp(marker_box.global_position, clampf(15.0 * delta, 0.0, 1.0))		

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

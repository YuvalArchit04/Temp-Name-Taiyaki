extends VehicleBody3D

@export var acceleration_force: float = 2000.0
@export var reverse_acceleration_force: float = 1500.0
@export var min_steering: float = 0.14
@export var max_steering: float = 0.65
@export var brake_force: float = 20.0
@export var speed_limit: float = 65
@export var reverse_speed_limit: float = 30.0
@export var force_change_rate: float = 5500.0
@export var speed_gain: float = 150.0
@export var steering_reference_speed: float = 40.0
@export var steering_change_rate: float = 2.5
@export var cornering_force_multiplier: float = 1.3
@export var sens: float = 0.04

@onready var speedometer: Label = $CanvasLayer/Label
@onready var van_cam: Camera3D = $CameraPivot/PitchPivot/SpringArm3D/VanCam
@onready var camera_pivot: Node3D = $CameraPivot
@onready var pitch_pivot: Node3D = $CameraPivot/PitchPivot
@onready var exit_point: Marker3D = $ExitPoint
@onready var exit_check: ShapeCast3D = $ExitPoint/ExitCheck
@onready var backdoor_left: MeshInstance3D = $Van/backdoors_left 
@onready var backdoor_right: MeshInstance3D = $Van/backdoors_right
@onready var left_closed_angle: float = backdoor_left.rotation_degrees.y
@onready var right_closed_angle: float = backdoor_right.rotation_degrees.y

var is_driving: bool = false
var leftdoors_open: bool = false
var rightdoors_open: bool = false

var camera_idle_time: float = 0.0
var camera_yaw_offset: float = 0.0
var smoothed_heading: float = 0.0
var door_speed: float = 5.0
var opening_angle: float = 90.0


var spawn_location: Vector3



func enter_vehicle() -> void:
	is_driving = true
	van_cam.current = true

func can_exit() -> bool:
	exit_check.force_shapecast_update()
	print("Blocked: ", exit_check.is_colliding())
	return not exit_check.is_colliding()

func exit_vehicle() -> void:
	is_driving = false
	van_cam.current = false

func _input(event: InputEvent) -> void:
	if is_driving and event is InputEventMouseMotion:
		camera_idle_time = 0.0
		camera_yaw_offset += deg_to_rad(-event.relative.x * sens)
		pitch_pivot.rotate_x(deg_to_rad(-event.relative.y * sens))
		pitch_pivot.rotation.x = clamp(pitch_pivot.rotation.x, deg_to_rad(-45), deg_to_rad(5))

func toggle_rightdoor():
	rightdoors_open = not rightdoors_open

func toggle_leftdoor():
	leftdoors_open = not leftdoors_open

func handle_doors(delta):
	if leftdoors_open:
		backdoor_left.rotation_degrees.y = lerpf(backdoor_left.rotation_degrees.y, left_closed_angle - opening_angle, clampf(door_speed * delta, 0.0, 1.0))
	else:
		backdoor_left.rotation_degrees.y = lerpf(backdoor_left.rotation_degrees.y, left_closed_angle, clampf(door_speed * delta, 0.0, 1.0))
	if rightdoors_open:
		backdoor_right.rotation_degrees.y = lerpf(backdoor_right.rotation_degrees.y, right_closed_angle + opening_angle, clampf(door_speed * delta, 0.0, 1.0))
	else:
		backdoor_right.rotation_degrees.y = lerpf(backdoor_right.rotation_degrees.y, right_closed_angle, clampf(door_speed * delta, 0.0, 1.0))

func update_camera(delta):
	var target_angle = rotation.y + PI

	smoothed_heading = lerp_angle(smoothed_heading, target_angle, clampf(3.0 * delta, 0.0, 1.0))
	camera_idle_time += delta
	camera_pivot.global_position = global_position + Vector3(0, 2.1, 0)
	if camera_idle_time >= 2.0:
		camera_yaw_offset = lerp_angle(camera_yaw_offset, 0.0, clampf(3.0 * delta, 0.0, 1.0))
	
	camera_pivot.rotation.y = smoothed_heading + camera_yaw_offset

func _physics_process(delta: float) -> void:

	update_camera(delta)
	handle_doors(delta)

	if global_position.y < -20:
		global_position = spawn_location
		linear_velocity = Vector3.ZERO
		angular_velocity = Vector3.ZERO
		global_rotation = Vector3.ZERO


	if is_driving:
		var speed = linear_velocity.length() * 3.6
		var forward_speed = linear_velocity.dot(global_transform.basis.z.normalized()) * 3.6
		var throttle = Input.get_axis("reverse", "accelerate")
		var target_speed: float
	
		if throttle < 0:
			target_speed = -reverse_speed_limit
		elif throttle == 0:
			target_speed = 0.0
		else:
			target_speed = speed_limit

		var speed_error = target_speed - forward_speed
		var turn = Input.get_axis("steer_right", "steer_left")
		var cornering_boost = lerpf(1.0, cornering_force_multiplier, absf(turn))
		var target_force = clampf(speed_error * speed_gain, -reverse_acceleration_force, acceleration_force * cornering_boost)

		if throttle == 0:
			target_force = 0.0

		engine_force = move_toward(engine_force, target_force, force_change_rate * delta)
	
		
		var current_steering = lerpf(max_steering, min_steering, pow(clampf(speed / steering_reference_speed, 0, 1), 2))
		var target_steering = turn * current_steering
		steering = move_toward(steering, target_steering, steering_change_rate * delta)

		if Input.is_action_pressed("brake"):
			brake = brake_force
		else:
			brake = 0

		speedometer.visible = true
		speedometer.text = "Speed: " + str(int(speed)) + " km/h"

	else:
		engine_force = 0
		steering = move_toward(steering, 0.0, steering_change_rate * delta)
		brake = brake_force
		speedometer.visible = false


extends Node3D

@export var camera_target = Node3D
@export var camera_container = Node3D
@export var camera_return = Node3D
@export var camera_player = CharacterBody3D
@export var camera = Camera3D
@export var pitch_max = 45
@export var pitch_min = -85
@export var aim_pitch_max = 85
@export var aim_pitch_min = -85 

@onready var handling_obstruction = false

var distance = Vector3()
@onready var avg_distance = 1
@onready var mouse_motion

@onready var cam_container = $"Camera Target/Camera Container"

var yaw = float()
var pitch = float()
var yaw_sens = 0.1
var pitch_sens = 0.1

var default_camera_offset := Vector3(0, 0, -4.5)

var target_fov = 75.0 

# Spring smoothing factors
var rotation_spring = 0.5
var position_spring = 0.25 # if this value is too low, camera will move into walls
var fov_spring = 0.25
var pitch_adjust_spring = 0.015

var invert = 1.0

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
func _input(event):
	if event is InputEventMouseMotion and Input.get_mouse_mode() != 0:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED) #always set to captured (confined mouse mode clamps yaw)
		mouse_motion = true
		yaw += -event.relative.x * (yaw_sens / 360) * avg_distance * invert
		pitch += -event.relative.y * (pitch_sens / 360) * avg_distance * invert
	else:
		mouse_motion = false
			

func _physics_process(delta):
	if Settings.camera_invert == true:
		invert = -1.0
	else:
		invert = 1.0
	
	# --- Controller input ---
	var cam_input_x = Input.get_axis("right_stick_right", "right_stick_left")
	var cam_input_y = Input.get_axis("right_stick_down", "right_stick_up")
	var stick_vector = Vector2(cam_input_x, cam_input_y)
	
	if camera_player.BINOCUCOM:
		var binoc_sens = 0.5 * pow((camera.fov / 70.0), 0.5)
		pitch_sens = binoc_sens
		yaw_sens = binoc_sens
		var cam_input_x_2 = Input.get_axis("left_stick_right", "left_stick_left")
		var cam_input_y_2 = Input.get_axis("left_stick_up", "left_stick_down")
		stick_vector = Vector2(cam_input_x + cam_input_x_2, cam_input_y_2)
	
	# Dead zone
	var dead_zone = 0.1
	var stick_magnitude = stick_vector.length()
	stick_magnitude = clamp(stick_magnitude, 0.0, 1.0)
	if stick_magnitude < dead_zone:
		stick_vector = Vector2.ZERO

	# Adjust yaw and pitch with dynamic scaling
	yaw += stick_vector.x * yaw_sens * delta * 1.75 * invert
	pitch += stick_vector.y * pitch_sens * delta * 1.75 * invert
	pitch = clamp(pitch, deg_to_rad(pitch_min), deg_to_rad(pitch_max))
	yaw_sens = 1.0
	pitch_sens = 0.75

	# --- Spring smoothing for rotation ---
	camera_target.rotation.y += (yaw - camera_target.rotation.y) * rotation_spring
	camera_target.rotation.x += (pitch - camera_target.rotation.x) * rotation_spring

	# --- Handle camera obstruction ---
	if camera_player.ray_to_cam.is_colliding():
		var wall_detect = camera_player.ray_to_cam.get_collider()
		var collision_point = camera_player.ray_to_cam.get_collision_point()
		if not wall_detect.is_in_group("player") or not wall_detect.is_in_group("NO CAM COL"):
			var current_pos = cam_container.global_transform.origin
			cam_container.global_transform.origin += (collision_point - current_pos) * position_spring

	if camera_player.BINOCUCOM or camera_player.FIRST_PERSON_MODE: #this works better here as opposed to the player's script. I should move all camera logic to this script, though.
		cam_container.global_transform.origin += (camera_player.binocucom_container.global_transform.origin - cam_container.global_transform.origin) * (position_spring / 2)
		camera.global_transform.origin = camera_player.binocucom_container.global_transform.origin
	else:
		# --- Floor/roof pitch adjustments ---
		
		camera.global_transform.origin = camera_return.global_transform.origin #this should only be set once
		
		if camera_player.direction:
			if camera_player.floor_or_roof != null:
				var target_pitch = -0.125 if camera_player.floor_or_roof.is_in_group("floor") else -0.375
				pitch += (target_pitch - pitch) * pitch_adjust_spring

	# FOV adjustments
	if camera_player.FIRST_PERSON_MODE: 
		target_fov = 75.0 #changing fov here doesn't really look good, but we can set these up as variables for the player to decide
		$"Audio Mouse Move".playing = false
	elif camera_player.BINOCUCOM:
		var zoom_target = target_fov
		var zoom = 0.0
		if Input.is_action_pressed("right_stick_up"):
			zoom = abs(Input.get_action_strength("right_stick_up"))
			zoom_target = 10.0
		elif Input.is_action_pressed("right_stick_down"):
			zoom = abs(Input.get_action_strength("right_stick_down"))
			zoom_target = 60.0
		if Input.is_action_pressed("LMB"):
			zoom = 1.0
			zoom_target = 15.0
		elif Input.is_action_pressed("RMB"):
			zoom = 1.0
			zoom_target = 60.0
		if zoom <= 0.1:
			zoom = 0.0
		zoom = clamp(zoom, 0.0, 1.0)
		var zoomed_fov = move_toward(target_fov, zoom_target, 0.7 * zoom)
		target_fov = lerp(target_fov, zoomed_fov, zoom)
		target_fov = clamp(target_fov, 15.0, 70.0)
		
		$"Audio Mouse Move".pitch_scale = clamp(0.7 * zoom, 0.5, 0.7)
		
		if zoom > 0.1:
			if not $"Audio Mouse Move".playing == true:
				$"Audio Mouse Move".playing = true
		else:
			$"Audio Mouse Move".playing = false
		
	elif camera_player.target != null:
		if camera_player.target.adj_fov:
			target_fov = 45.0
		$"Audio Mouse Move".playing = false
	else:
		target_fov = 75.0 #standard fov
		$"Audio Mouse Move".playing = false
	camera.fov += (target_fov - camera.fov) * fov_spring


func rotate_yaw():
	yaw += 1

extends Node3D

signal coin_picked_up
@export var value = 1
@export var can_fall_h = true
@export var can_fall = true
@export var particle: CPUParticles3D
@export var lerp_to_player = false
@export var trail = Trail3D
@onready var rays_h = [$"RayCast3D H", $"RayCast3D H2"]
@onready var rays_v = $"RayCast3D V"
@onready var player = null
@onready var pickup_sound: AudioStreamPlayer = $"Pickup Sound"
@onready var pickup_sound_2: AudioStreamPlayer = $"Pickup Sound2"
@onready var pickup_sound_3: AudioStreamPlayer = $"Pickup Sound3"
var lerp_val = 0.0

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

var spawn_flash_frame_max = 20
var spawn_flash_frames = 0

var num_x
var num_z
var num_y

var fall_buffer = 0
var fall_buffer_max = 30

func _ready():
	reparent.call_deferred(get_tree().current_scene) #prevents from despawning if original parent despawns
	num_x = randf_range(-3, 3)
	num_z = randf_range(-3, 3)
	num_y = -0.75

func _physics_process(delta):
	if spawn_flash_frames < spawn_flash_frame_max:
		spawn_flash_frames += 1
	else:
		if not can_fall and is_instance_valid(player): # conditions to pick up coin
			if lerp_to_player:
				if trail != null:
					trail.emitting = true
				lerp_val = lerp(lerp_val, 1.0, 0.033)
				#swirl orbit lerp
				var to_target: Vector3 = player.global_position + Vector3(0.0, 1.0, 0.0) - global_position
				var swirl_angle: float = deg_to_rad(179.0) * (1.0 - lerp_val)
				var to_target_gate = clamp(to_target.length() / 2.0, 0.0, 1.0)
				var curved_dir: Vector3 = to_target.rotated(Vector3.UP, swirl_angle * (1 - to_target_gate))
				global_position = global_position.lerp(global_position + curved_dir, lerp_val)
			else:
				lerp_val = 1.0
			if lerp_val >= 0.5:
				coin_picked_up.connect(player.hud.coin_anim)
				coin_picked_up.emit() #do coin things... might set global coins variable and maybe same for player health to make scene transfering easy
				Update.coins += value
				
				pickup_sound.reparent(get_tree().current_scene)
				pickup_sound.finished.connect(pickup_sound.queue_free, CONNECT_ONE_SHOT)
				pickup_sound.play()
				if pickup_sound_2 != null:
					pickup_sound_2.reparent(get_tree().current_scene)
					pickup_sound_2.finished.connect(pickup_sound_2.queue_free, CONNECT_ONE_SHOT)
					pickup_sound_2.play()
				if pickup_sound_3 != null:
					pickup_sound_3.reparent(get_tree().current_scene)
					pickup_sound_3.finished.connect(pickup_sound_3.queue_free, CONNECT_ONE_SHOT)
					pickup_sound_3.play()
				if is_instance_valid(particle):
					particle.reparent(get_tree().current_scene)
					particle.one_shot = true
					particle.emitting = true
					particle.finished.connect(particle.queue_free)
				queue_free()
		
		
	
	if fall_buffer < fall_buffer_max:
		fall_buffer += 1
	else:
		for ray in rays_h:
			if ray.is_colliding():
				var col = ray.get_collider()
				if not col.is_in_group("Player") and not col.is_in_group("Enemy") and not col.is_in_group("CAMERA"):
					can_fall_h = false
		
		if rays_v.is_colliding():
			var col = rays_v.get_collider()
			if not col.is_in_group("Player") and not col.is_in_group("Enemy") and not col.is_in_group("CAMERA"):
				can_fall = false
	if can_fall:
		num_y = lerpf(num_y, 1, 0.05)
		position.y -= (gravity * num_y) * delta
		if can_fall_h:
			position.z += delta * lerpf(num_z, 0, .1)
			position.x += delta * lerpf(num_x, 0, .1)
		

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		player = body #signal that player has been in contact with the coin


func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.is_in_group("hitbox"):
		var scene_root = get_tree().current_scene
		var player_sly = scene_root.get_node("Player_ Sly")
		player = player_sly
	# if hitbox is player's do pickup and add coin

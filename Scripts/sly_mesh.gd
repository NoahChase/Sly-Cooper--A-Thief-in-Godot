extends Node3D

@export var player = CharacterBody3D
@export var tail_ik = Node3D

@onready var anim_tree = $AnimationTree
@onready var anim_player = $AnimationPlayer
@onready var skeleton = $metarig/Skeleton3D
@export var tail_001_attachment = BoneAttachment3D
@export var hips_center_attachment = BoneAttachment3D
@export var cane_hitbox = Area3D
@export var cane_pickpocket_hitbox = Area3D
@onready var hips = $"metarig/Skeleton3D/Hips Center Attachment"

@export var sound_jump: bool = false:
		set(do_sound_jump):
			sound_jump = do_sound_jump
			if sound_jump == true:
				$"SLY SOUNDS/Locomotion/JUMP".pitch_scale = randf_range(1.1, 1.6)
				$"SLY SOUNDS/Locomotion/JUMP".play()
				sound_jump = false
@export var sound_step: bool = false:
		set(do_sound_step):
			sound_step = do_sound_step
			if sound_step == true:
				$"SLY SOUNDS/Locomotion/STEP".pitch_scale = randf_range(0.4, 1.2)
				$"SLY SOUNDS/Locomotion/STEP".play()
				sound_step = false
@export var sound_thief_jump: bool = false:
		set(do_sound_thief_jump):
			sound_thief_jump = do_sound_thief_jump
			if sound_thief_jump == true:
				$"SLY SOUNDS/Locomotion/THIEF JUMP".pitch_scale = randf_range(0.6, 0.9)
				$"SLY SOUNDS/Locomotion/THIEF JUMP".play()
				sound_thief_jump = false
@export var sound_punch: bool = false:
		set(do_sound_punch):
			sound_punch = do_sound_punch
			if sound_punch == true:
				$"SLY SOUNDS/Combat/PUNCH".pitch_scale = randf_range(0.6, 1.0)
				$"SLY SOUNDS/Combat/PUNCH".play()
				sound_punch = false
@export var sound_hit_swoosh: bool = false:
		set(do_sound_hit_swoosh):
			sound_hit_swoosh = do_sound_hit_swoosh
			if sound_hit_swoosh == true:
				$"SLY SOUNDS/Combat/HIT SWOOSH".pitch_scale = randf_range(0.6, 0.9)
				$"SLY SOUNDS/Combat/HIT SWOOSH".play()
				sound_hit_swoosh = false
@export var sound_get_punched: bool = false:
		set(do_sound_get_punched):
			sound_get_punched = do_sound_get_punched
			if sound_get_punched == true:
				$"SLY SOUNDS/Combat/GET PUNCHED".pitch_scale = randf_range(0.4, 1.0)
				$"SLY SOUNDS/Combat/GET PUNCHED".play()
				sound_get_punched = false

@onready var torso_ik: SkeletonIK3D = $"metarig/Skeleton3D/TORSO IK"
@onready var torso_ik2: SkeletonIK3D = $"metarig/Skeleton3D/TORSO IK2"
@onready var torso_ik_target: Node3D = $"TORSO IK TARGET"

@onready var heel_l_at: Node3D = $"metarig/Skeleton3D/Heel L Attachment/Heel L At"
@onready var heel_r_at: Node3D = $"metarig/Skeleton3D/Heel R Attachment/Heel R At"
@onready var toe_l_at: Node3D = $"metarig/Skeleton3D/Toe L Attachment/Toe L At"
@onready var toe_r_at: Node3D = $"metarig/Skeleton3D/Toe R Attachment/Toe R At"


@onready var bod_mat = load("res://Assets/Materials/New Sly Body.tres")
@onready var head_mat = load("res://Assets/Materials/New Sly Head.tres")

var foot_ik_blend = 0.0

func _ready():
	#torso_ik.active = true
	torso_ik2.start()
	torso_ik.start()
	UnlockableManager.unlockable_changed.connect(_on_unlockable_changed)
	set_skin_color()

func _physics_process(delta: float) -> void:
	### Footsteps:
	#$"metarig/Skeleton3D/Toe L Attachment/RayCast3D".global_transform.origin = $"metarig/Skeleton3D/Toe L Attachment".global_transform.origin
	#$"metarig/Skeleton3D/Toe R Attachment/RayCast3D".global_transform.origin = $"metarig/Skeleton3D/Toe R Attachment".global_transform.origin
	#var foot_rays = [$"metarig/Skeleton3D/Toe L Attachment/RayCast3D", $"metarig/Skeleton3D/Toe R Attachment/RayCast3D"]
	#for ray in foot_rays:
		#ray.force_raycast_update()
		#if ray.is_colliding():
			#sound_step = true
	
	if anim_tree.get("parameters/state/current_state") == "rope":
		$metarig/Skeleton3D/FOOT_FRONT_IK.start() 
		$"metarig/Skeleton3D/FOOT_FRONT_ HEEL_IK".start()
		$metarig/Skeleton3D/FOOT_BACK_IK.start()
		if anim_tree.get("parameters/rope_state/current_state") == "rope_idle":
			foot_ik_blend = lerp(foot_ik_blend, 1.0, 0.125)
			if $"Rope Raycasts/RayCast3D_FRONT".is_colliding():
				
				var toe_col = $"Rope Raycasts/RayCast3D_FRONT".get_collision_point()
				var heel_col = $"Rope Raycasts/RayCast3D_FRONT".get_collision_point()
				
				var bone_heel = heel_r_at.global_transform.origin
				var bone_toe = toe_r_at.global_transform.origin
				

				
				$"FOOT FRONT IK TARGET".global_transform.origin = lerp($"FOOT FRONT IK TARGET".global_transform.origin, toe_col, 0.125)
				$"FOOT FRONT HEEL IK TARGET".global_transform.origin = lerp($"FOOT FRONT HEEL IK TARGET".global_transform.origin, heel_col, 0.2)
			elif $"Rope Raycasts2/RayCast3D_FRONT".is_colliding():
				
				var toe_col = $"Rope Raycasts2/RayCast3D_FRONT".get_collision_point()
				var heel_col = $"Rope Raycasts2/RayCast3D_FRONT".get_collision_point()
				
				var bone_heel = heel_r_at.global_transform.origin
				var bone_toe = toe_r_at.global_transform.origin
				

				
				$"FOOT FRONT IK TARGET".global_transform.origin = lerp($"FOOT FRONT IK TARGET".global_transform.origin,toe_col, 0.125 / 2)
				$"FOOT FRONT HEEL IK TARGET".global_transform.origin = lerp($"FOOT FRONT HEEL IK TARGET".global_transform.origin, heel_col,0.2 / 2)
			else:
				foot_ik_blend = lerp(foot_ik_blend, 0.0, 0.125)
			
			if $"Rope Raycasts/RayCast3D_BACK".is_colliding():
				var back_col = $"Rope Raycasts/RayCast3D_BACK".get_collision_point()
				$"FOOT BACK IK TARGET".global_transform.origin = lerp($"FOOT BACK IK TARGET".global_transform.origin,back_col,0.125)
			elif $"Rope Raycasts2/RayCast3D_BACK".is_colliding():
				var back_col = $"Rope Raycasts2/RayCast3D_BACK".get_collision_point()
				$"FOOT BACK IK TARGET".global_transform.origin = lerp($"FOOT BACK IK TARGET".global_transform.origin,back_col,0.125 / 2)
			else:
				foot_ik_blend = lerp(foot_ik_blend, 0.0, 0.125)
		else:
			foot_ik_blend = 0.0
	else:
		foot_ik_blend = 0.0
		$metarig/Skeleton3D/FOOT_FRONT_IK.stop()
		$metarig/Skeleton3D/FOOT_BACK_IK.stop()
		$"metarig/Skeleton3D/FOOT_FRONT_ HEEL_IK".stop()
	$metarig/Skeleton3D/FOOT_FRONT_IK.influence = foot_ik_blend * 0.0625
	$"metarig/Skeleton3D/FOOT_FRONT_ HEEL_IK".influence = foot_ik_blend
	$metarig/Skeleton3D/FOOT_BACK_IK.influence = foot_ik_blend
		

func _on_cane_hitbox_hit_landed() -> void:
	sound_punch = true

func _on_unlockable_changed(id):
	if id == "skin_silhouette":
		set_skin_color()

func set_skin_color():
	if UnlockableManager.unlockables["skin_silhouette"].unlocked:
		if UnlockableManager.unlockables["skin_silhouette"].active:
			bod_mat.albedo_color = Color.BLACK
			head_mat.albedo_color = Color.BLACK
		else:
			bod_mat.albedo_color = Color.WHITE
			head_mat.albedo_color = Color.WHITE

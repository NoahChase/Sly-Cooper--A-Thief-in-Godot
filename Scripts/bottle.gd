extends Node3D

signal bottle_picked_up(bottle)
signal bottle_vis

@export var particle: CPUParticles3D

@export var sound_bottle_tap: bool = false:
		set(do_sound_bottle_tap):
			sound_bottle_tap = do_sound_bottle_tap
			if sound_bottle_tap == true:
				$"Bottle Tap Sound".pitch_scale = randf_range(0.575, 0.625)
				$"Bottle Tap Sound".play()
				sound_bottle_tap = false
@export var picked_up = false

@onready var bottle_mesh = $"BOTTLE ROT/BOTTLE"
@onready var bottle_break_sound: AudioStreamPlayer = $"Bottle Break Sound"


func _ready() -> void:
	await get_tree().create_timer(randf_range(0.0, 0.25)).timeout
	$"BOTTLE ROT/BOTTLE/AnimationPlayer".speed_scale = randf_range(0.85, 1.15)
	$"BOTTLE ROT/BOTTLE/AnimationPlayer".play("idle")

func _on_area_3d_body_entered(body: Node3D) -> void: #maybe do a transparent bottle and have it drop coins? on timer turn it into a coin?
	if body.is_in_group("Player"):
		if not picked_up:
			picked_up = true
			bottle_break_sound.play()
			if is_instance_valid(particle):
				particle.reparent(get_tree().current_scene)
				particle.one_shot = true
				particle.emitting = true
				particle.finished.connect(particle.queue_free)
			var player = body
			var parent = self.get_parent()
			self.bottle_vis.connect(Callable(player.hud, "bottle_anim"))
			bottle_vis.emit()
			self.bottle_picked_up.connect(Callable(parent, "on_bottle_picked_up")) #connect pick-up node to its parent manager (so bottle to bottle_manager)
			emit_signal("bottle_picked_up", self)
			$"BOTTLE ROT/BOTTLE/AnimationPlayer".stop()
			print("bottle picked up on bottle's script")

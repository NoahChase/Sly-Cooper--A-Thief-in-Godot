extends GPUParticles3D

@export var textures: Array[String] = []

func _ready():
	if textures.size() > 0:
		# Pick a random index from the array
		var random_path = textures.pick_random()
		
		# Load the resource from the path
		var tex = load(random_path)
		
		# Apply it to the material
		# Note: Ensure you have assigned a StandardMaterial3D to 'Material Override' in the Inspector!
		if material_override:
			material_override.albedo_texture = tex
		else:
			push_error("No Material Override assigned to the GPUParticles3D!")
	emitting = true
	$Queue_Free_Timer.start(lifetime)

func _on_queue_free_timer_timeout() -> void:
	queue_free()

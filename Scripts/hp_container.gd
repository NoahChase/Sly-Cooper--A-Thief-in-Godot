extends Node3D
@export var parent = get_parent()
@export var invincible = false #needed for coin purses etc. necessary for anything that isn't expected to change in this script when hit.
@export var maxHP = 3
@export var hp = 3
@export var get_kb = false
@export var can_take_damage = true
@export var damage_flash_time = 1.5
@export var hurtboxes : Array[Area3D] = []
@export var load_death_screen_on_death = false
@export var spawn_hurt_particle = false
@onready var damage_flash_timer = $"Damage Flash Timer"
@onready var pow_particle = preload("res://Scenes/Particles/pow_particle.tscn")

signal damage_taken
signal health_is_zero
signal update_health_bar(hp)

func _ready() -> void:
	parent = get_parent()

func _physics_process(delta: float) -> void:
	hp = clamp(hp, 0, maxHP)
	
	if not invincible:
		if hp <= 0:
			health_is_zero.emit()
			# Stop further damage processing
			can_take_damage = false
			
			## show death screen can be connected to a world manager node by the health_is_zero signal
			## right now, it's placed in the player's script, and the enemy connects to health_is_zero by deleting itself
		elif hp <= 0: #this be sloppy for now (shouldn't need to check every physics frame)
			if Update.coins >= 50:
				Update.coins -= 50
				add_hp(20)
	
	for hurtbox in hurtboxes:
		if hurtbox.is_hit:
			if can_take_damage == true:
				damage_taken.emit()
				##hurtbox.rotation.x += 1
				if not invincible:
					hp -= hurtbox.damage
					update_health_bar.emit(hp)
				#print(parent, " hp = ", hp)
				can_take_damage = false
				damage_flash_timer.start(damage_flash_time)
				hurtbox.is_hit = false
				if spawn_hurt_particle == true:
					spawn_hurt_text()

func show_death_screen() -> void:
	var death_screen = get_parent().get_parent().get_node("DeathScreen")
	Engine.time_scale = 0.0
	process_mode = Node.PROCESS_MODE_ALWAYS
	death_screen.visible = true	
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	

func _on_damage_flash_timer_timeout() -> void:
	can_take_damage = true
	


func add_hp(num):
	print("ADD HP", num)
	if hp >= maxHP:
		Update.coins += 10
	else:
		hp += num
		
	if hp > maxHP:
		hp = maxHP
		

func spawn_hurt_text():
	var hurt_text = pow_particle.instantiate()
	add_child(hurt_text)
	hurt_text.global_transform.origin = global_transform.origin

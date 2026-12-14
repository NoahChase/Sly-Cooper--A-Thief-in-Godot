extends Node

var collected_bottles: Dictionary[String, bool] = {}

func bottle_key(bottle: Node) -> String:
	var level := get_tree().current_scene
	return "%s:%s" % [level.scene_file_path, level.get_path_to(bottle)]

@onready var update_timer := Timer.new()

var coins = 0
var coins_max = 9999999

var current_bottles = -1
var current_bottles_max = -1

func _ready():
	update_timer.wait_time = 0.25
	update_timer.one_shot = false
	update_timer.autostart = true
	add_child(update_timer)
	update_timer.timeout.connect(_on_update_timer_timeout)

func _on_update_timer_timeout():
	pass# Do expensive update here

var count = 1

func _physics_process(delta: float) -> void:
	if count < 6:
		count += 1
	if count == 6:
		count = 0

func add_coin(num):
	if coins < coins_max:
		coins += num

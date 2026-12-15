extends Node3D
@export var track_main = AudioStreamPlayer2D
@export var track_sneak = AudioStreamPlayer2D
@export var track_chase = AudioStreamPlayer2D
@export var main_vol = 0.0
@export var sneak_vol = 0.0
@export var chase_vol = 0.0

enum {MAIN, SNEAK, CHASE}
var current_track = MAIN

var track_selected = false

func _ready() -> void:
	if Settings.music_on != true:
		track_main_out(0.0)
		track_sneak_out(0.0)
		track_chase_out(0.0)
		

func _physics_process(delta: float) -> void:
	if Settings.music_on == false:
		track_main_out(0.0)
		track_sneak_out(0.0)
		track_chase_out(0.0)
		track_selected = false
	#else:
	#	if current_track == CHASE:
	#		if track_chase.volume_db < -50:
	#			track_selected = false
	#	if current_track == SNEAK:
	#		if track_sneak.volume_db < -50:
	#			track_selected = false
	#	if current_track == MAIN:
	#		if track_main.volume_db < -50:
	#			track_selected = false
	#	
	#	if track_selected == false:
	#		track_main_in()

	match current_track:
		CHASE:
			track_chase_in()
			track_sneak_out(5.0)
			track_main_out(5.0)
		SNEAK:
			track_sneak_in()
			track_main_out(5.0)
			track_chase_out(5.0)
		MAIN:
			track_main_in()
			track_sneak_out(5.0)
			track_chase_out(5.0)

func track_main_out(time = 5.0):
	var tween = create_tween()
	tween.tween_property(track_main, "volume_db", -80.0, time)
func track_sneak_out(time = 5.0):
	var tween = create_tween()
	tween.tween_property(track_sneak, "volume_db", -80.0, time)
func track_chase_out(time = 5.0):
	var tween = create_tween()
	tween.tween_property(track_chase, "volume_db", -80.0, time)

func track_main_in():
	current_track = MAIN
	var tween = create_tween()
	if Settings.music_on == true:
		tween.tween_property(track_main, "volume_db", -5.0, 0.5)
		track_selected = true
func track_sneak_in():
	current_track = SNEAK
	var tween = create_tween()
	if Settings.music_on == true:
		tween.tween_property(track_sneak, "volume_db", 0.0, 0.5)
		track_selected = true
func track_chase_in():
	current_track = CHASE
	var tween = create_tween()
	if Settings.music_on == true:
		tween.tween_property(track_chase, "volume_db", 0.0, 0.5)

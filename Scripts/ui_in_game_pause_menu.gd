extends Control

enum {PAUSE, CONTROLS, UPGRADES}
@onready var screen = PAUSE

@export var pause_menu = Control
@export var controls_menu = Control
@export var upgrades_menu = Control

func _ready() -> void:
	change_screen(PAUSE)
	visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_released("triangle"):
		if screen == PAUSE:
			_on_resume_button_pressed()
		else:
			change_screen(PAUSE)

func change_screen(menu):
	screen = menu
	match screen:
		PAUSE:
			pause_menu.visible = true
			pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS
			controls_menu.visible = false
			controls_menu.process_mode = Node.PROCESS_MODE_DISABLED
			upgrades_menu.visible = false
			upgrades_menu.process_mode = Node.PROCESS_MODE_DISABLED
		CONTROLS:
			pause_menu.visible = false
			pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
			controls_menu.visible = true
			controls_menu.process_mode = Node.PROCESS_MODE_ALWAYS
			upgrades_menu.visible = false
			upgrades_menu.process_mode = Node.PROCESS_MODE_DISABLED
		UPGRADES:
			upgrades_menu.set_text()
			pause_menu.visible = false
			pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
			controls_menu.visible = false
			controls_menu.process_mode = Node.PROCESS_MODE_DISABLED
			upgrades_menu.visible = true
			upgrades_menu.process_mode = Node.PROCESS_MODE_ALWAYS

func _on_pause() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_parent().process_mode = Node.PROCESS_MODE_DISABLED
	visible = true
	$"UI Mouse Controller".process_mode = Node.PROCESS_MODE_ALWAYS
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)

func _on_resume_button_pressed() -> void:
	get_parent().process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_DISABLED
	visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	$"UI Mouse Controller".process_mode = Node.PROCESS_MODE_DISABLED

func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_upgrades_button_pressed() -> void:
	change_screen(UPGRADES)


func _on_upgrades_menu_main_manu_pressed() -> void:
	change_screen(PAUSE)


func _on_controls_menu_return_button() -> void:
	change_screen(PAUSE)


func _on_controls_button_pressed() -> void:
	change_screen(CONTROLS)

extends Control

func _ready():
	# Make mouse visible and confine to screen
	$"UI Mouse Controller".process_mode = Node.PROCESS_MODE_ALWAYS

func close_menu_buttons() -> void:
	$"Start Button".visible = false
	$"Credits Button".visible = false
	$"Quit Button".visible = false

func opem_menu_buttons() -> void:
	$SlyCooperClassicTitleLogo.visible = true
	$"Start Button".visible = true
	$"Credits Button".visible = true
	$"Quit Button".visible = true

func close_credits_menu() -> void:
	$CreditsMenu.visible = false
	$CreditsMenu.process_mode = Node.PROCESS_MODE_DISABLED

func open_credits_menu() -> void:
	$CreditsMenu.visible = true
	$CreditsMenu.process_mode = Node.PROCESS_MODE_ALWAYS

func _on_start_button_pressed() -> void:
	# Make mouse visible and confine to screen
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
	$"UI Mouse Controller".process_mode = Node.PROCESS_MODE_DISABLED
	$"UI Mouse Controller".visible = false
	$"Loading Label".visible = true
	$SlyCooperClassicTitleLogo.visible = false
	close_menu_buttons()
	await get_tree().create_timer(.1).timeout
	get_tree().change_scene_to_file("res://Scenes/Worlds/paris.tscn")
	

func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_control_button_pressed() -> void:
	close_menu_buttons()
	open_credits_menu()
	$SlyCooperClassicTitleLogo.visible = false


func _on_resume_button_pressed() -> void:
	opem_menu_buttons()
	close_credits_menu()
	

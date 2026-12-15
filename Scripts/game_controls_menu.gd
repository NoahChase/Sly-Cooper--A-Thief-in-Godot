extends Control

signal return_button
signal music_button

func _ready() -> void:
	if Settings.camera_invert == true:
		$"CenterContainer/Settings Button/Music Button/Camera Button".text = str("Camera - Inverted")
	else:
		$"CenterContainer/Settings Button/Music Button/Camera Button".text = str("Camera - Modern")
	if Settings.music_on == true:
		$"CenterContainer/Settings Button/Music Button".text = str("Music - On")
	else:
		$"CenterContainer/Settings Button/Music Button".text = str("Music - Off")

func _on_music_button_pressed() -> void:
	music_button.emit()
	Settings.music_on = !Settings.music_on
	if Settings.music_on == true:
		$"CenterContainer/Settings Button/Music Button".text = str("Music - On")
	else:
		$"CenterContainer/Settings Button/Music Button".text = str("Music - Off")


func _on_camera_button_pressed() -> void:
	Settings.camera_invert = !Settings.camera_invert
	if Settings.camera_invert == true:
		$"CenterContainer/Settings Button/Music Button/Camera Button".text = str("Camera - Inverted")
	else:
		$"CenterContainer/Settings Button/Music Button/Camera Button".text = str("Camera - Modern")


func _on_return_button_pressed() -> void:
	return_button.emit()

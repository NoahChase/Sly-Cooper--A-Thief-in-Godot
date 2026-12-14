extends Control
signal resume_pressed

func signal_resume():
	resume_pressed.emit()

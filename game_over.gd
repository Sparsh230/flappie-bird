
extends CanvasLayer

signal restart


func _ready():
	var restart_button = find_child("RestartButton", true, false)

	if restart_button == null:
		push_error("RestartButton not found!")
		return

	if not restart_button.pressed.is_connected(_on_restart_button_pressed):
		restart_button.pressed.connect(_on_restart_button_pressed)


func _on_restart_button_pressed() -> void:
	restart.emit()

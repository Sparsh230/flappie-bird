
extends Area2D

signal hit


func _ready():
	monitoring = true
	set_collision_mask_value(1, true)

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Bird":
		hit.emit()

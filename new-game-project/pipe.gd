
extends Area2D

signal hit
signal scored

var already_scored: bool = false


func _ready():
	monitoring = true
	set_collision_mask_value(1, true)

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	$ScoreArea.monitoring = true
	$ScoreArea.set_collision_mask_value(1, true)

	if not $ScoreArea.body_entered.is_connected(_on_score_area_body_entered):
		$ScoreArea.body_entered.connect(_on_score_area_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Bird":
		hit.emit()


func _on_score_area_body_entered(body: Node2D) -> void:
	if body.name == "Bird" and not already_scored:
		already_scored = true
		scored.emit()

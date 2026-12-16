extends Area2D

signal collect

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Birdy":
		collect.emit()
		queue_free()

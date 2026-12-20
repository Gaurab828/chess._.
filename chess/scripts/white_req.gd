extends Button
@onready var req_to_black=$"../../black_action"

func _on_pressed() -> void:
	req_to_black.visible=true

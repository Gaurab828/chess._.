extends Button
@onready var req_to_white=$"../../white_action"
func _on_pressed() -> void:
	req_to_white.visible=true

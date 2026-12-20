extends Button
@onready var cancel=$".."


func _on_pressed() -> void:
	cancel.visible=false

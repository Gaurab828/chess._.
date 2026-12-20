extends Button

@onready var request=$".."

func _on_pressed() -> void:
	request.visible=false

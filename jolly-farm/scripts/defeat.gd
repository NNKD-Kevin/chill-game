extends Node2D


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/map.tscn")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

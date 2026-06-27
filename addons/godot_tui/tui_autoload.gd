extends Node


func _enter_tree() -> void:
	var keypress = preload("res://addons/godot_tui/keypress.gd").new()
	add_child(keypress)

	var render = preload("res://addons/godot_tui/render_ascii.gd").new()
	add_child(render)

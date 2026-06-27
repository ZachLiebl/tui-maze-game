@tool
extends EditorPlugin


func _enter_tree() -> void:
	add_autoload_singleton("GodotTUI", "res://addons/godot_tui/tui_autoload.gd")


func _exit_tree() -> void:
	remove_autoload_singleton("GodotTUI")

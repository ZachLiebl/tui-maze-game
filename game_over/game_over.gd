extends Control


func _ready() -> void:
	if OS.has_environment("GODOT_TUI"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		get_tree().change_scene_to_file("res://world/world.tscn")

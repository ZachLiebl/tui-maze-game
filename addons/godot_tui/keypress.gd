extends Node

var thread: Thread
var mutex: Mutex
var pending_keys: Array[String] = []

var debug := false

var held_actions: Dictionary = {}  # action_name -> time remaining (in seconds)
var hold_duration := 0.05

func _ready() -> void:
	if not OS.has_environment("GODOT_TUI"):
		return
	debug = OS.has_environment("GODOT_TUI_DEBUG")
	mutex = Mutex.new()
	thread = Thread.new()
	thread.start(_stdin_reader)

func _stdin_reader() -> void:
	while true:
		var line = OS.read_string_from_stdin()
		if line.is_empty():
			break
		mutex.lock()
		pending_keys.append(line.strip_edges())
		mutex.unlock()

func _process(delta: float) -> void:
	var keys: Array[String] = []
	if mutex:
		mutex.lock()
		keys = pending_keys.duplicate()
		pending_keys.clear()
		mutex.unlock()

	for key in keys:
		_register_keypress(key)

	_update_held_actions(delta)

func _register_keypress(key_str: String) -> void:
	var action_name = _string_to_action(key_str)
	if action_name == "":
		if debug:
			print("No action mapping found for: ", key_str)
		return

	# Immediately release any other held directional action so turns feel instant
	for existing_action in held_actions.keys():
		if existing_action != action_name:
			Input.action_release(existing_action)
	held_actions.clear()

	if not held_actions.has(action_name):
		Input.action_press(action_name)
		if debug:
			print("action_press: ", action_name)

	held_actions[action_name] = hold_duration

func _update_held_actions(delta: float) -> void:
	var expired: Array = []

	for action_name in held_actions.keys():
		held_actions[action_name] -= delta
		if held_actions[action_name] <= 0.0:
			expired.append(action_name)

	for action_name in expired:
		held_actions.erase(action_name)
		Input.action_release(action_name)
		if debug:
			print("action_release: ", action_name)

func _string_to_action(key_str: String) -> String:
	match key_str:
		"UP":
			return "ui_up"
		"DOWN":
			return "ui_down"
		"LEFT":
			return "ui_left"
		"RIGHT":
			return "ui_right"
		_:
			return ""

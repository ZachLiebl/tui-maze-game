extends CharacterBody3D

@export var speed := 5.0
@export var jump_velocity := 4.5
@export var mouse_sensitivity := 0.002
@export var rotation_speed := 3.0

var score := 0
var _gravity := ProjectSettings.get_setting("physics/3d/default_gravity") as float


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_RESIZE_DISABLED, true)
	add_to_group("player")
	_add_hjkl_keys()


func _add_hjkl_keys() -> void:
	_add_key_to_action("ui_left", KEY_H)
	_add_key_to_action("ui_down", KEY_J)
	_add_key_to_action("ui_up", KEY_K)
	_add_key_to_action("ui_right", KEY_L)


func _add_key_to_action(action: String, keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	InputMap.action_add_event(action, event)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		$Camera3D.rotate_x(-event.relative.y * mouse_sensitivity)
		$Camera3D.rotation.x = clampf($Camera3D.rotation.x, -1.5, 1.5)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	var turn := -Input.get_axis("ui_left", "ui_right")
	rotate_y(turn * rotation_speed * delta)

	var forward := Input.get_axis("ui_down", "ui_up")
	if forward != 0:
		velocity = -transform.basis.z * forward * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

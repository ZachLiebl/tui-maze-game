extends CharacterBody3D

@export var speed := 2.0

var _player: Node3D
var _maze_gen: Node
var _gravity := ProjectSettings.get_setting("physics/3d/default_gravity") as float
var _dead := false
var _path: Array = []
var _waypoint_index: int = 0


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_maze_gen = get_node("/root/World/MazeGenerator")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	if _path.is_empty() or Engine.get_physics_frames() % 30 == 0:
		_recompute_path()

	_follow_path()

	move_and_slide()

	if _dead:
		return

	if get_tree().current_scene.has_meta("game_over"):
		return

	for i in get_slide_collision_count():
		var body := get_slide_collision(i).get_collider()
		if body == _player:
			_dead = true
			get_tree().current_scene.set_meta("game_over", true)
			get_tree().call_deferred("change_scene_to_file", "res://game_over/game_over.tscn")


func _recompute_path() -> void:
	if not _player or not _maze_gen or not _maze_gen.has_method("find_path"):
		return
	_path = _maze_gen.find_path(global_position, _player.global_position)
	_waypoint_index = 0


func _follow_path() -> void:
	if not _player:
		return

	if _waypoint_index < _path.size():
		var target: Vector3 = _path[_waypoint_index]
		var dist := global_position.distance_to(target)
		if dist < 0.5:
			_waypoint_index += 1
			if _waypoint_index >= _path.size():
				_path = []

	if _waypoint_index < _path.size():
		var target: Vector3 = _path[_waypoint_index]
		var dir := (target - global_position).normalized()
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
	else:
		var dir := (_player.global_position - global_position)
		dir.y = 0
		dir = dir.normalized()
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed

	look_at(_player.global_position, Vector3.UP)

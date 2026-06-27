extends CanvasLayer

var _player: Node3D
var _bar: ColorRect


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")

	_bar = ColorRect.new()
	_bar.color = Color.WHITE
	_bar.size = Vector2(1280, 48)
	_bar.position = Vector2(0, 0)
	add_child(_bar)


func _process(_delta: float) -> void:
	if not _player:
		return

	var enemies := get_tree().get_nodes_in_group("enemy")
	var closest_dist := INF
	for e in enemies:
		if not is_instance_valid(e):
			continue
		var d := _player.global_position.distance_to(e.global_position)
		if d < closest_dist:
			closest_dist = d

	var max_dist: float = 150.0
	var t: float = clamp(closest_dist / max_dist, 0.0, 1.0)

	_bar.size = Vector2(1280 * t, 48)
	_bar.position = Vector2(640 - _bar.size.x * 0.5, 0)

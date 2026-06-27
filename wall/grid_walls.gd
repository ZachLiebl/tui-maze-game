extends GridMap


func _ready() -> void:
	var positions := [
		Vector3i(0, 0, -5), Vector3i(1, 0, -5), Vector3i(2, 0, -5),
		Vector3i(3, 0, -5), Vector3i(4, 0, -5), Vector3i(5, 0, -5),
		Vector3i(3, 1, -5), Vector3i(4, 1, -5),
		Vector3i(-2, 0, 2), Vector3i(-2, 0, 3), Vector3i(-2, 0, 4),
		Vector3i(4, 0, 2), Vector3i(4, 0, 3), Vector3i(4, 0, 4),
	]
	for p in positions:
		set_cell_item(p, 0)

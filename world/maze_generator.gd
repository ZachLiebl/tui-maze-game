@tool
extends Node3D


@export_range(5, 25, 2) var cells: int = 9
@export_range(1, 12) var tile_size: int = 9
@export var wall_height: float = 0.8

@export var enemy_count: int = 5
@export var coin_count: int = 15
@export var enemy_scene: PackedScene
@export var coin_scene: PackedScene

@export var generate: bool = false:
	set(v):
		generate = false
		generate_maze()

var _grid: Array
var _block_scene: PackedScene
var _grid_size: int
var _maze_offset: float


func _ready() -> void:
	_block_scene = preload("res://wall/block.tscn")
	generate_maze()


func generate_maze() -> void:
	_grid_size = cells * 2 + 1
	_maze_offset = -_grid_size * tile_size * 0.5

	for child in get_children():
		if child.is_class("StaticBody3D"):
			remove_child(child)
			child.queue_free()

	_grid = []
	for z in range(_grid_size):
		var row: Array = []
		for x in range(_grid_size):
			row.append(1)
		_grid.append(row)

	_carve(1, 1)
	_add_rooms()

	for z in range(_grid_size):
		_grid[z][0] = 1
		_grid[z][_grid_size - 1] = 1
	for x in range(_grid_size):
		_grid[0][x] = 1
		_grid[_grid_size - 1][x] = 1

	var root: Node = get_tree().edited_scene_root if Engine.is_editor_hint() else self
	for z in range(_grid_size):
		for x in range(_grid_size):
			if _grid[z][x] == 1:
				var block = _block_scene.instantiate()
				block.scale = Vector3(tile_size, 1, tile_size)
				block.position = Vector3(
					x * tile_size + tile_size * 0.5 + _maze_offset,
					0,
					z * tile_size + tile_size * 0.5 + _maze_offset
				)
				add_child(block)
				if Engine.is_editor_hint() and root:
					block.set_owner(null)

	if Engine.is_editor_hint():
		print("Maze %dx%d cells, tile_size=%d generated" % [cells, cells, tile_size])
		return

	_spawn_objects()


func _carve(x: int, z: int) -> void:
	_grid[z][x] = 0

	var dirs := [
		[0, -2],
		[0, 2],
		[-2, 0],
		[2, 0],
	]
	dirs.shuffle()

	for dir in dirs:
		var nx = x + dir[0]
		var nz = z + dir[1]
		if nx <= 0 or nx >= _grid_size - 1 or nz <= 0 or nz >= _grid_size - 1:
			continue
		if _grid[nz][nx] != 1:
			continue
		_grid[z + dir[1] / 2][x + dir[0] / 2] = 0
		_carve(nx, nz)


func _add_rooms() -> void:
	var rng := RandomNumberGenerator.new()
	for gx in range(3, _grid_size - 3, 6):
		for gz in range(3, _grid_size - 3, 6):
			if rng.randf() < 0.3:
				for dx in range(-1, 2):
					for dz in range(-1, 2):
						_grid[gz + dz][gx + dx] = 0


func get_passage_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for z in range(_grid_size):
		for x in range(_grid_size):
			if _grid[z][x] == 0:
				cells.append(Vector2i(x, z))
	return cells


func _spawn_objects() -> void:
	var passages: Array[Vector2i] = get_passage_cells()
	var player_cell := world_to_cell(Vector3(-72, 0, -72))
	var far: Array[Vector2i] = []
	for c in passages:
		if c.distance_to(player_cell) > 4:
			far.append(c)
	passages = far
	passages.shuffle()

	var idx := 0
	for i in range(enemy_count):
		if idx >= passages.size():
			break
		if not enemy_scene:
			continue
		var pos := cell_to_world(passages[idx])
		pos.y = 0
		var inst := enemy_scene.instantiate()
		inst.position = pos
		add_child(inst)
		idx += 1

	for i in range(coin_count):
		if idx >= passages.size():
			break
		if not coin_scene:
			continue
		var pos := cell_to_world(passages[idx])
		pos.y = 0.5
		var inst := coin_scene.instantiate()
		inst.position = pos
		add_child(inst)
		idx += 1


func find_path(from_world: Vector3, to_world: Vector3) -> Array:
	var from_cell := world_to_cell(from_world)
	var to_cell := world_to_cell(to_world)

	from_cell = _snap_to_passage(from_cell)
	to_cell = _snap_to_passage(to_cell)

	if not _is_passage(from_cell) or not _is_passage(to_cell):
		return []

	var open_set: Array = [from_cell]
	var came_from := {}
	var g_score := {from_cell: 0}

	while open_set.size() > 0:
		var current := _lowest_f(open_set, g_score, to_cell)
		open_set.erase(current)

		if current == to_cell:
			return _reconstruct(came_from, current)

		for neighbor in _neighbors(current):
			var tentative = g_score[current] + 1
			if tentative < g_score.get(neighbor, INF):
				came_from[neighbor] = current
				g_score[neighbor] = tentative
				if not neighbor in open_set:
					open_set.append(neighbor)

	return []


func world_to_cell(pos: Vector3) -> Vector2i:
	var gx := clampi(int(floor((pos.x - _maze_offset) / tile_size)), 0, _grid_size - 1)
	var gz := clampi(int(floor((pos.z - _maze_offset) / tile_size)), 0, _grid_size - 1)
	return Vector2i(gx, gz)


func cell_to_world(cell: Vector2i) -> Vector3:
	return Vector3(
		cell.x * tile_size + tile_size * 0.5 + _maze_offset,
		0,
		cell.y * tile_size + tile_size * 0.5 + _maze_offset
	)


func _snap_to_passage(cell: Vector2i) -> Vector2i:
	if _is_passage(cell):
		return cell
	for r in range(1, 6):
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				var nx = cell.x + dx
				var nz = cell.y + dz
				if nx >= 0 and nx < _grid_size and nz >= 0 and nz < _grid_size:
					if _grid[nz][nx] == 0:
						return Vector2i(nx, nz)
	return cell


func _is_passage(cell: Vector2i) -> bool:
	return _grid[cell.y][cell.x] == 0


func _lowest_f(open_set: Array, g_score: Dictionary, to: Vector2i) -> Vector2i:
	var best = open_set[0]
	var best_f = g_score.get(best, INF) + best.distance_to(to)
	for i in range(1, open_set.size()):
		var f = g_score.get(open_set[i], INF) + open_set[i].distance_to(to)
		if f < best_f:
			best_f = f
			best = open_set[i]
	return best


func _neighbors(cell: Vector2i) -> Array:
	var result: Array = []
	var dirs := [Vector2i(0, -2), Vector2i(0, 2), Vector2i(-2, 0), Vector2i(2, 0)]
	for d in dirs:
		var nx = cell.x + d.x
		var nz = cell.y + d.y
		if nx < 0 or nx >= _grid_size or nz < 0 or nz >= _grid_size:
			continue
		var wx = cell.x + d.x / 2
		var wz = cell.y + d.y / 2
		if _grid[nz][nx] == 0 and _grid[wz][wx] == 0:
			result.append(Vector2i(nx, nz))
	return result


func _reconstruct(came_from: Dictionary, current: Vector2i) -> Array:
	var path: Array = []
	while current in came_from:
		path.push_front(cell_to_world(current))
		current = came_from[current]
	path.push_front(cell_to_world(current))
	return path

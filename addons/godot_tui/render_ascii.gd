extends Node

const ASCII_CHARS := " .:-=+*#%@"
const CHAR_ASPECT := 2.0  # terminal char height/width ratio
var COLS := 100
var ROWS := 40

func _ready() -> void:
	if not OS.has_environment("GODOT_TUI"):
		return
	_resize_grid()

func _resize_grid() -> void:
	var tw := 100
	var th := 40

	if OS.has_environment("GODOT_TUI_COLS"):
		tw = OS.get_environment("GODOT_TUI_COLS").to_int()
	if OS.has_environment("GODOT_TUI_ROWS"):
		th = maxi(OS.get_environment("GODOT_TUI_ROWS").to_int() - 1, 10)

	if OS.has_environment("GODOT_TUI_COLS") and OS.has_environment("GODOT_TUI_ROWS"):
		COLS = tw
		ROWS = th
		return

	if not OS.has_environment("GODOT_TUI_COLS") and OS.has_environment("COLUMNS"):
		tw = OS.get_environment("COLUMNS").to_int()
	if not OS.has_environment("GODOT_TUI_ROWS") and OS.has_environment("LINES"):
		th = maxi(OS.get_environment("LINES").to_int() - 1, 10)

	COLS = tw
	ROWS = th

func _enter_tree() -> void:
	if not OS.has_environment("GODOT_TUI"):
		return
	get_window().visible = false

func _process(_delta: float) -> void:
	if not OS.has_environment("GODOT_TUI"):
		return
	await RenderingServer.frame_post_draw

	var img := get_viewport().get_texture().get_image()
	img.resize(COLS, ROWS, Image.INTERPOLATE_BILINEAR)

	var output := ""
	for y in ROWS:
		for x in COLS:
			var c := img.get_pixel(x, y)
			var brightness := (c.r + c.g + c.b) / 3.0
			var idx := int(brightness * (ASCII_CHARS.length() - 1))
			output += ASCII_CHARS[idx]
		output += "\n"

	print("\u001b[H" + output)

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

	var viewport_size: Vector2i = get_viewport().size
	if viewport_size.x <= 0 or viewport_size.y <= 0:
		COLS = tw
		ROWS = th
		return

	var viewport_ar := float(viewport_size.x) / float(viewport_size.y)
	var target_ratio := viewport_ar * CHAR_ASPECT  # cols per row

	var cols := roundi(th * target_ratio)
	if cols <= tw:
		COLS = cols
		ROWS = th
	else:
		COLS = tw
		ROWS = roundi(tw / target_ratio)

	COLS = maxi(COLS, 10)
	ROWS = maxi(ROWS, 5)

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

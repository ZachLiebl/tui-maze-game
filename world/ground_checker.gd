extends MeshInstance3D


func _ready() -> void:
	var size := 128
	var step := 16
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)

	for y in range(size):
		for x in range(size):
			var light := (x / step + y / step) % 2 == 0
			img.set_pixel(x, y, Color.WHITE if light else Color(0.15, 0.15, 0.15))

	var tex := ImageTexture.create_from_image(img)

	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.uv1_scale = Vector3(20, 20, 1)
	material_override = mat

@tool
extends Control


func _ready() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1, 1, 1)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.41, 0.41, 0.41, 1)
	mesh.surface_set_material(0, mat)

	var shape := BoxShape3D.new()
	shape.size = Vector3(1, 1, 1)

	var library := MeshLibrary.new()
	library.create_item(0)
	library.set_item_name(0, "Wall")
	library.set_item_mesh(0, mesh)
	library.set_item_shape(0, shape)

	var err := ResourceSaver.save(library, "res://wall/wall_mesh_library.tres")
	if err == OK:
		var label := Label.new()
		label.text = "MeshLibrary saved! Close this and open world.tscn."
		label.position = Vector2(20, 20)
		add_child(label)

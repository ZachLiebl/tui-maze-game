extends Area3D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	$MeshInstance3D.rotate_y(delta * 2.0)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		body.score += 1
		queue_free()

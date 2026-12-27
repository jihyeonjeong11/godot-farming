@tool
class_name BigRockObject extends RockObject


func default_state() -> Dictionary:
	return {"health": data.max_health}


func _apply_data() -> void:
	if not is_node_ready() or data == null:
		return
	sprite.texture = data.texture

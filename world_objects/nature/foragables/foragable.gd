@tool
class_name Foragable extends WorldObject


func default_state() -> Dictionary:
	return {"variant": -1}


func get_drop_item_id() -> StringName:
	if not data.item_id.is_empty():
		return data.item_id
	return StringName("%s_%d" % [data.id, state["variant"]])


func _apply_data() -> void:
	if not is_node_ready() or data == null or data.texture == null:
		return
	if int(state.get("variant", -1)) < 0:
		state["variant"] = randi() % data.variant_count
	var size := Vector2(data.texture.get_width() / float(data.variant_count), data.texture.get_height())
	var sheet := data.texture
	var origin := Vector2.ZERO
	if sheet is AtlasTexture:
		origin = sheet.region.position
		sheet = sheet.atlas
	var tex := AtlasTexture.new()
	tex.atlas = sheet
	tex.region = Rect2(origin + Vector2(size.x * int(state["variant"]), 0), size)
	sprite.texture = tex
	sprite.offset = Vector2(-size.x / 2.0, -size.y)

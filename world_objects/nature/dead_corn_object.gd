@tool
class_name DeadCornObject extends GrassObject

const VARIANTS := [
	Rect2(0, 0, 32, 64),
]


func default_state() -> Dictionary:
	return {"health": 1, "variant": -1}


func on_interact() -> void:
	if is_cut:
		return
	destroy()


func _apply_data() -> void:
	if not is_node_ready() or data == null or data.texture == null:
		return
	if state.get("variant", -1) < 0:
		state["variant"] = randi() % VARIANTS.size()
	var rect: Rect2 = VARIANTS[int(state["variant"])]
	var sheet := data.texture
	var origin := Vector2.ZERO
	if sheet is AtlasTexture:
		origin = sheet.region.position
		sheet = sheet.atlas
	var stalk := AtlasTexture.new()
	stalk.atlas = sheet
	stalk.region = Rect2(origin + rect.position, rect.size)
	sprite.texture = stalk
	sprite.offset = Vector2(-rect.size.x / 2.0, -rect.size.y)

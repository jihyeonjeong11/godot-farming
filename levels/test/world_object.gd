extends Node2D

# gameState.ObjectMap 받아서 삭제와 추가, 변형 담당


func _ready() -> void:
	spawn_buildings()
	spawn_objects()


func _unhandled_input(event: InputEvent) -> void:
	# 테스트용 나중에 지움.
	# 세이브랑 로드
	# 날짜 지나게
	pass

func remove_object() -> void:
	pass

func spawn_buildings() -> void:
	var level: Dictionary = FarmPos.farmable_maps.get(SnapshotActions.level_id_of(self), {})
	var buildings: Dictionary = level.get("building", {})
	for id: String in buildings:
		var data: Dictionary = buildings[id]
		var start: Vector2i = data["pos"]["cell"]
		var building: Building = load(data["scene"]).instantiate()
		building.position = Vector2(start.x + data["sizeX"] * 0.5, start.y + data["sizeY"]) * Constants.tile_size
		add_child(building)


func spawn_objects() -> void:
	var objects: Dictionary = GameState.object_snapshots.get(SnapshotActions.level_id_of(self), {})
	var occupied := {}
	for node: Node2D in get_tree().get_nodes_in_group(&"object"):
		occupied[SnapshotActions.get_cell_from_pos(node.global_position)] = true
	for cell: Vector2i in objects.keys():
		if occupied.has(cell) or not objects[cell].has("id"):
			continue
		spawn_object(cell, objects[cell]["id"])


func spawn_object(cell: Vector2i, id: StringName) -> void:
	var object := WorldObjectDB.create(id)
	if object == null:
		return
	object.position = SnapshotActions.get_pos_from_cell(cell)
	if object.data.initial_scale != Vector2.ZERO:
		object.scale = object.data.initial_scale
	add_child(object)

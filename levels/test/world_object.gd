extends Node2D

# gameState.ObjectMap 받아서 삭제와 추가, 변형 담당


func _ready() -> void:
	spawn_objects()
	# MapManager.world_object_updated.connect


func _unhandled_input(event: InputEvent) -> void:
	# 테스트용 나중에 지움.
	# 세이브랑 로드
	# 날짜 지나게
	pass


func spawn_objects() -> void:
	var objects: Dictionary = GameState.object_snapshots.get(SnapshotActions.level_id_of(self), {})
	for cell: Vector2i in objects.keys():
		spawn_object(cell, objects[cell]["id"])


func spawn_object(cell: Vector2i, id: StringName) -> void:
	var object := WorldObjectDB.create(id)
	if object == null:
		return
	object.position = SnapshotActions.get_pos_from_cell(cell)
	if object.data.initial_scale != Vector2.ZERO:
		object.scale = object.data.initial_scale
	add_child(object)

class_name SnapshotActions extends Node

const OBJECT := "object"
const SOIL := "soil"
const FARM_SCENE_PATH := "res://levels/farm/farm_latest.tscn"

const WATER_COLLECTOR_ID := &"water_collector"
const WATER_PER_DAY := 10
const MAX_WATER := 30

static func collect_water() -> void:
	for cell: Vector2i in cells_with(OBJECT):
		var slot := get_slot(cell, OBJECT)
		if slot.get("id", &"") != WATER_COLLECTOR_ID or not slot.has("state"):
			continue
		var state: Dictionary = slot["state"]
		state["water_deposit"] = mini(int(state.get("water_deposit", 0)) + WATER_PER_DAY, MAX_WATER)

static func extinguish_fires() -> void:
	for cell: Vector2i in cells_with(OBJECT):
		var slot := get_slot(cell, OBJECT)
		if slot.get("id", &"") != &"bonfire" or not slot.has("state"):
			continue
		slot["state"]["is_on"] = false

static func populate(obj: WorldObject, state: Dictionary) -> Dictionary:
	var level_id := level_id_of(obj)
	if level_id.is_empty():
		return state
	var objects: Dictionary = GameState.object_snapshots.get_or_add(level_id, {})
	var cell := get_cell_from_pos(obj.global_position)
	var entry: Dictionary = objects.get(cell, {})
	if entry.has("state"):
		return entry["state"]
	objects[cell] = {"id": obj.data.id, "state": state}
	return state


static func remove(obj: WorldObject) -> void:
	var level_id := level_id_of(obj)
	if level_id.is_empty() or not obj.persistent:
		return
	var objects: Dictionary = GameState.object_snapshots.get(level_id, {})
	for cell in obj.data.cells_from(get_cell_from_pos(obj.global_position)):
		objects.erase(cell)


static func level_id_of(node: Node) -> String:
	var n := node
	while n != null and n is not BaseLevel:
		n = n.get_parent()
	return "" if n == null else String((n as BaseLevel).level_id)


static func till(cell: Vector2i) -> void:
	if not is_farm() or not get_slot(cell, SOIL).is_empty():
		return
	set_slot(cell, SOIL, {"watered": false})


static func water(cell: Vector2i) -> void:
	if not is_farm():
		return
	var soil := get_slot(cell, SOIL)
	if not soil.is_empty():
		soil["watered"] = true


static func dry_all_soil() -> void:
	for cell: Vector2i in farm_snapshot():
		var soil := get_slot(cell, SOIL)
		if not soil.is_empty():
			soil["watered"] = false
			
static func spread() -> void:
	for cell: Vector2i in cells_with(OBJECT):
		var slot := get_slot(cell, OBJECT)
		if not slot.has("id"):
			continue
		var data := WorldObjectDB.get_data(slot["id"])
		if data == null or data.type != DataTypes.ObjectType.Nature or not slot.has("state"):
			continue
		if data is TreeObjectData:
			spread_tree(cell, slot, data)
			continue
		match data.id:
			&"grass", &"rock":
				spread_to_neighbors(cell, slot)

const SPREAD_CHANCE := 0.65
const NEIGHBOR_CHANCE := 0.25
const NEIGHBORS_4: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]


static func spread_to_neighbors(cell: Vector2i, slot: Dictionary) -> void:
	if randf() >= SPREAD_CHANCE:
		return
	for dir in NEIGHBORS_4:
		var target := cell + dir
		if not is_spawnable(target) or randf() >= NEIGHBOR_CHANCE:
			continue
		set_slot(target, OBJECT, nature_entry(slot["id"]))


const TREE_SEED_CHANCE := 0.15
const TREE_SEED_RADIUS := 3
const NEIGHBORS_8: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
	Vector2i(-1, 0), Vector2i(1, 0),
	Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]


static func spread_tree(cell: Vector2i, slot: Dictionary, data: TreeObjectData) -> void:
	if data.max_growth_stage == 0 or int(slot["state"].get("growth_stage", 0)) < data.max_growth_stage or randf() >= TREE_SEED_CHANCE:
		return
	var r := TREE_SEED_RADIUS
	var target := cell + Vector2i(randi_range(-r, r), randi_range(-r, r))
	if not is_spawnable(target):
		return
	set_slot(target, OBJECT, tree_entry(slot["id"], false))


static func spawn_nature(mature: bool) -> void:
	for level_id: String in GameState.interactable_snapshots:
		var map: Dictionary = GameState.interactable_snapshots[level_id]
		var objects: Dictionary = GameState.object_snapshots.get_or_add(level_id, {})
		var tables := nature_tables(level_id)
		var rng := RandomNumberGenerator.new()
		var day := int(GameState.current_time["day"])
		for cell: Vector2i in map:
			if not is_spawnable(cell, level_id):
				continue
			rng.seed = hash([GameState.world_seed, level_id, day, mature, cell])
			var entry := roll_table(tables[FarmPos.CellTerrains.find_key(map[cell])], rng, mature)
			if not entry.is_empty():
				objects[cell] = entry


static func nature_tables(level_id: String) -> Dictionary:
	match level_id:
		"farm":
			var dirt := {
				&"grass": 0.12, &"rock": 0.03, &"dead_tree": 0.015, &"red_pine_tree": 0.015,
				&"sunflower": 0.002, &"blueberry": 0.002, &"dead_corn": 0.002,
			}
			return {"Dirt": dirt, "Red_Dirt": dirt}
		"forest":
			return {"Green_Dirt": {
				&"grass": 0.1, &"red_pine_tree": 0.04, &"dead_tree": 0.01, &"rock": 0.015,
				&"blueberry": 0.004, &"morel": 0.004, &"chanterelle": 0.004,
			}}
		"ruin":
			return {"Red_Dirt": {
				&"grass": 0.12, &"rock": 0.03, &"dead_tree": 0.02, &"dead_corn": 0.02,
			}}
	return {}


static func roll_table(table: Dictionary, rng: RandomNumberGenerator, mature: bool) -> Dictionary:
	var daily_ratio := 0.02
	var roll := rng.randf()
	for id: StringName in table:
		roll -= table[id] * (1.0 if mature else daily_ratio)
		if roll < 0.0:
			return tree_entry(id, mature) if WorldObjectDB.get_data(id) is TreeObjectData else nature_entry(id)
	return {}


static func roll_nature(table: Dictionary, mature: bool) -> Dictionary:
	match RandomNumberGenerator.new().rand_weighted(PackedFloat32Array(table["weights"])):
		0:
			var trees: Array = table["trees"]
			return {} if trees.is_empty() else tree_entry(trees.pick_random(), mature)
		1:
			return nature_entry(table["grass"])
		2:
			return nature_entry(table["rock"])
		3:
			return nature_entry(table["flower"])
		4:
			return nature_entry(table["blueberry"])
		5:
			return nature_entry(table["morel"])
		6:
			return nature_entry(table["chanterelle"])
		8:
			return nature_entry(table["dead_corn"])
	return {}
	


static func tree_entry(id: StringName, mature: bool) -> Dictionary:
	var data := WorldObjectDB.get_data(id) as TreeObjectData
	if data == null:
		return {}
	var stage := data.max_growth_stage if mature else 0
	return {"id": id, "state": {
		"health": data.health_at(stage),
		"growth_stage": stage,
		"days_until_harvest": data.days_until_harvest,
	}}


static func nature_entry(id: StringName) -> Dictionary:
	var data := WorldObjectDB.get_data(id)
	if data == null:
		return {}
	return {"id": id, "state": {
		"health": data.max_health,
		"variant": -1,
	}}


static func has_mature_tree_near(cell: Vector2i) -> bool:
	for dir in NEIGHBORS_8:
		var slot := get_slot(cell + dir, OBJECT)
		if not slot.has("id"):
			continue
		var data := WorldObjectDB.get_data(slot.get("id", &""))
		if data is TreeObjectData and int(slot.get("state", {}).get("growth_stage", 0)) >= data.max_growth_stage:
			return true
	return false


static func is_spawnable(cell: Vector2i, level_id: String = GameState.FARM_LEVEL_ID) -> bool:
	if not get_slot(cell, OBJECT, level_id).is_empty() or not get_slot(cell, SOIL, level_id).is_empty():
		return false
	var map: Dictionary = GameState.interactable_snapshots.get(level_id, {})
	return map.has(cell) and nature_tables(level_id).has(FarmPos.CellTerrains.find_key(map[cell]))


static func grow_objects() -> void:
	for cell: Vector2i in cells_with(OBJECT):
		var slot := get_slot(cell, OBJECT)
		if not slot.has("id"):
			continue
		var id: StringName = slot["id"]
		var data := WorldObjectDB.get_data(id)
		if data == null or not slot.has("state"):
			continue
		if data.type == DataTypes.ObjectType.Crops:
			if get_slot(cell, SOIL).get("watered", false):
				CropObject.grow(slot["state"], data)
		elif data is TreeObjectData:
			TreeObject.grow(slot["state"], data, not has_mature_tree_near(cell))


static func cells_with(slot: String, level_id: String = GameState.FARM_LEVEL_ID) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if slot == OBJECT:
		cells.assign(GameState.object_snapshots.get(level_id, {}).keys())
		return cells
	var snapshot: Dictionary = GameState.snapshots.get(level_id, {})
	for cell: Vector2i in snapshot:
		if snapshot[cell].has(slot):
			cells.append(cell)
	return cells


static func get_slot(cell: Vector2i, slot: String, level_id: String = GameState.FARM_LEVEL_ID) -> Dictionary:
	if slot == OBJECT:
		return GameState.object_snapshots.get(level_id, {}).get(cell, {})
	return GameState.snapshots.get(level_id, {}).get(cell, {}).get(slot, {})


static func set_slot(cell: Vector2i, slot: String, value: Dictionary) -> void:
	if slot == OBJECT:
		GameState.object_snapshots.get_or_add(GameState.FARM_LEVEL_ID, {})[cell] = value
		return
	farm_snapshot().get_or_add(cell, {})[slot] = value


static func clear_slot(cell: Vector2i, slot: String) -> void:
	if slot == OBJECT:
		GameState.object_snapshots.get(GameState.FARM_LEVEL_ID, {}).erase(cell)
		return
	var entry: Dictionary = farm_snapshot().get(cell, {})
	entry.erase(slot)
	if entry.is_empty():
		farm_snapshot().erase(cell)


static func is_farm() -> bool:
	var scene := (Engine.get_main_loop() as SceneTree).current_scene
	return scene != null and scene.scene_file_path == FARM_SCENE_PATH


static func get_cell_from_pos(pos: Vector2) -> Vector2i:
	return Vector2i((pos / Constants.tile_size).floor())


static func get_pos_from_cell(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * Constants.tile_size + CursorActions.PLACED_BASE_OFFSET


static func farm_snapshot() -> Dictionary:
	return GameState.snapshots.get_or_add(GameState.FARM_LEVEL_ID, {})

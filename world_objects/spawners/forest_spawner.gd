class_name ForestSpawner extends WorldObject

const HARVESTABLE_SPAWN_CHANGE = 0.05

@export var trees: Array[WorldObjectData] = [
	preload("res://world_objects/tres/dead_tree.tres")
]
@export var grass: WorldObjectData = preload("res://world_objects/tres/grass.tres")
@export var rock: WorldObjectData = preload("res://world_objects/tres/rock.tres")
@export var flower: WorldObjectData = preload("res://world_objects/tres/sunflower.tres")
@export var blueberry: WorldObjectData = preload("res://world_objects/tres/blueberry.tres")
@export var morel: WorldObjectData = preload("res://world_objects/tres/morel.tres")
@export var chanterelle: WorldObjectData = preload("res://world_objects/tres/chanterelle.tres")
@export var tree_weight := 1.0
@export var grass_weight := 3.0
@export var rock_weight := 1.0
@export var flower_weight := HARVESTABLE_SPAWN_CHANGE
@export var blueberry_weight := HARVESTABLE_SPAWN_CHANGE
@export var morel_weight := HARVESTABLE_SPAWN_CHANGE
@export var chanterelle_weight := HARVESTABLE_SPAWN_CHANGE
@export var empty_weight := 1.0

func _ready() -> void:
	super()
	spawn.call_deferred()


func spawn() -> void:
	var level_id := SnapshotActions.level_id_of(self)
	if level_id.is_empty():
		return
	var snapshot: Dictionary = GameState.snapshots.get_or_add(level_id, {})
	var cell := SnapshotActions.get_cell_from_pos(global_position)
	var slot: Dictionary = snapshot.get(cell, {})
	if not slot.has(SnapshotActions.OBJECT):
		var entry := SnapshotActions.roll_nature(spawn_table(), true)
		if entry.is_empty():
			queue_free()
			return
		slot[SnapshotActions.OBJECT] = entry
		snapshot[cell] = slot
	var object := WorldObjectDB.create(slot[SnapshotActions.OBJECT].get("id", &""))
	if object != null:
		object.position = position
		if object.data.initial_scale != Vector2.ZERO:
			object.scale = object.data.initial_scale
		get_parent().add_child(object)
	queue_free()


func spawn_table() -> Dictionary:
	var tree_ids: Array[StringName] = []
	for tree in trees:
		if tree != null:
			tree_ids.append(tree.id)
	return {
		"weights": [tree_weight, grass_weight, rock_weight, flower_weight, blueberry_weight, morel_weight, chanterelle_weight, empty_weight],
		"trees": tree_ids,
		"grass": grass.id if grass != null else &"",
		"rock": rock.id if rock != null else &"",
		"flower": flower.id if flower != null else &"",
		"blueberry": blueberry.id if blueberry != null else &"",
		"morel": morel.id if morel != null else &"",
		"chanterelle": chanterelle.id if chanterelle != null else &"",
	}

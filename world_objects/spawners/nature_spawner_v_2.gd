class_name NatureSpawnerV2 extends Node2D

const HARVESTABLE_SPAWN_CHANGE = 0.05

var natures : Array[Dictionary] = [
	{"scene": preload("res://world_objects/tres/dead_tree.tres"),
	"chance": 0.4
	},
	{"scene": preload("res://world_objects/tres/morel.tres"),
	"chance": 0.4
	},
	{"scene": preload("res://world_objects/tres/chanterelle.tres"),
	"chance": 0.4
	},
]
#
#@export var trees: Array[WorldObjectData] = [
	#preload("res://world_objects/tres/dead_tree.tres"),
	#preload("res://world_objects/tres/red_pine_tree.tres"),
#]
#@export var grass: WorldObjectData = preload("res://world_objects/tres/grass.tres")
#@export var rock: WorldObjectData = preload("res://world_objects/tres/rock.tres")
#@export var flower: WorldObjectData = preload("res://world_objects/tres/sunflower.tres")
#@export var blueberry: WorldObjectData = preload("res://world_objects/tres/blueberry.tres")
#@export var morel: WorldObjectData = preload("res://world_objects/tres/morel.tres")
#@export var chanterelle: WorldObjectData = preload("res://world_objects/tres/chanterelle.tres")
#@export var dead_corn: WorldObjectData = preload("res://world_objects/tres/dead_corn.tres")
#@export var tree_weight := 1.0
#@export var grass_weight := 3.0
#@export var rock_weight := 1.0
#@export var flower_weight := HARVESTABLE_SPAWN_CHANGE
#@export var blueberry_weight := HARVESTABLE_SPAWN_CHANGE
#@export var morel_weight := HARVESTABLE_SPAWN_CHANGE
#@export var chanterelle_weight := HARVESTABLE_SPAWN_CHANGE
#@export var empty_weight := 1.0
#@export var dead_corn_weight := HARVESTABLE_SPAWN_CHANGE

func _ready() -> void:
	print('spawner')
	
	# 좌표 조사
	# 해당 좌표에 어떤 오브젝트가 있는지? - return
	# back 외에 어떤 layer가 덮어져 있는지? - return
	# for nature in natures
	# 타일 조건에 따라 확률 계산
	# 통과 시 spawn
	spawn()


func spawn() -> void:
	var cell := SnapshotActions.get_cell_from_pos(global_position)
	var level_id := SnapshotActions.level_id_of(self)
	if not SnapshotActions.get_slot(cell, SnapshotActions.OBJECT, level_id).is_empty():
		return
	var map: Dictionary = GameState.interactable_snapshots.get(level_id, {})
	if not map.has(cell):
		return
	for nature in natures:
		if not nature["scene"].can_spawn_on(map[cell]):
			continue
		if randf() >= nature["chance"]:
			continue
		var object := WorldObjectDB.create(nature["scene"].id)
		if object == null:
			continue
		object.position = SnapshotActions.get_pos_from_cell(cell)
		get_parent().add_child(object)
		return

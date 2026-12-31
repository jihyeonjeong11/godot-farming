extends Node

const NATURES: Array[Dictionary] = [
	{"data": preload("res://world_objects/tres/clumps/big_rock.tres"), "chance": 0.1},
	{"data": preload("res://world_objects/tres/dead_tree.tres"), "chance": 0.4},
	{"data": preload("res://world_objects/tres/red_pine_tree.tres"), "chance": 0.1},
	{"data": preload("res://world_objects/tres/mushroom.tres"), "chance": 0.2},
	{"data": preload("res://world_objects/tres/radiated_mushroom.tres"), "chance": 0.2},
	{"data": preload("res://world_objects/tres/sunflower.tres"), "chance": 0.1},
	{"data": preload("res://world_objects/tres/blueberry.tres"), "chance": 0.1},
]






	
# 레벨네임, 좌표, 타겟 타일(dirt -> tilledDirt 등)
func update_snapshot(current_scene: StringName, pos: Vector2i, target_tile) -> void:
	pass

# 레벨네임, 좌표, 오브젝트, action - harvest, 
func update_object_snapshot(current_scene: StringName, pos: Vector2i, target_object, action) -> void:
	pass

	
# instance_scenes
func dungeon_scenes() -> Array[String]:
	return [
		
	]

func _ready() -> void:
	# 리스너 object_placed, object_deleted (vector2i, size, map_key)
	build_maps()
	place_spawners()
	spawn_natures()
	place_buildings()
	
func build_maps() -> void:
	for key in FarmPos.farmable_maps:
		GameState.interactable_snapshots[key] = FarmPos.farmable_maps[key]["interactable_snapshots"]

func place_spawners() -> void:
	GameState.spawner_shopshots.clear()
	for level_id: String in GameState.interactable_snapshots:
		var spawners: Dictionary = {}
		var cells: Array = GameState.interactable_snapshots[level_id].keys()
		cells.shuffle()
		var spawner_number: int = FarmPos.farmable_maps[level_id]["spawner_number"]
		for i in cells.size():
			spawners[cells[i]] = FarmPos.SpawnerPresence.on if i < spawner_number else FarmPos.SpawnerPresence.off
		GameState.spawner_shopshots[level_id] = spawners
		
func spawn_natures() -> void:
	GameState.object_snapshots.clear()
	for level_id: String in GameState.spawner_shopshots:
		var spawners: Dictionary = GameState.spawner_shopshots[level_id]
		var terrains: Dictionary = GameState.interactable_snapshots[level_id]
		var objects: Dictionary = {}
		var first_day: Dictionary = FarmPos.farmable_maps[level_id].get("first_day_objects", {})
		for cell: Vector2i in first_day:
			place_nature(objects, terrains, cell, first_day[cell])
		for cell: Vector2i in spawners:
			if spawners[cell] != FarmPos.SpawnerPresence.on:
				continue
			var id := pick_nature(terrains[cell])
			if id.is_empty():
				continue
			place_nature(objects, terrains, cell, id)
		GameState.object_snapshots[level_id] = objects


func place_buildings() -> void:
	for level_id: String in FarmPos.farmable_maps:
		var objects: Dictionary = GameState.object_snapshots.get_or_add(level_id, {})
		var buildings: Dictionary = FarmPos.farmable_maps[level_id].get("building", {})
		for id: String in buildings:
			var building: Dictionary = buildings[id]
			var start: Vector2i = building["pos"]["cell"]
			for y in building["sizeY"]:
				for x in building["sizeX"]:
					objects[start + Vector2i(x, y)] = {"building": id}


func place_nature(objects: Dictionary, terrains: Dictionary, cell: Vector2i, id: StringName) -> bool:
	var data := WorldObjectDB.get_data(id)
	var cells := data.cells_from(cell)
	if not cells.all(func(c: Vector2i) -> bool: return terrains.has(c) and data.can_spawn_on(terrains[c]) and not objects.has(c)):
		return false
	for c in cells:
		objects[c] = {"anchor": cell}
	objects[cell] = SnapshotActions.tree_entry(id, true) if data is TreeObjectData else {"id": id}
	return true


func pick_nature(terrain: FarmPos.CellTerrains) -> StringName:
	for nature in NATURES:
		var data: WorldObjectData = nature["data"]
		if data.id.is_empty() or not data.can_spawn_on(terrain):
			continue
		if randf() < nature["chance"]:
			return data.id
	return &""

#
#func _build_map(root: Node) -> Dictionary:
	#var map: Dictionary = {}
	#var back := root.get_node_or_null(NodePath("Tilemap/%s" % CursorActions.BACK_LAYER)) as TileMapLayer
	#if back == null:
		#return map
	#var tile_layers: Array[TileMapLayer] = []
	#for layer: TileMapLayer in root.get_node(^"Tilemap").find_children("*", "TileMapLayer", true, false):
		#if layer.tile_set != null:
			#tile_layers.append(layer)
	#var building_rects: Array[Rect2] = []
	#for layer in tile_layers:
		#building_rects.append_array(_large_tile_rects(layer, root))
	#var reserved_rects: Array[Rect2] = []
	#for node in root.find_children("*", "", true, false):
		#if node is Building:
			#building_rects.append_array(_building_rects(node, root))
		#elif node is LocationTrigger:
			#reserved_rects.append_array(_trigger_rects(node, root))
		#elif node is Marker2D or node.name == &"HomeSteader":
			#reserved_rects.append(_arrival_rect(node, root))
		#elif node is WorldObject and node is not NatureSpawner and node is not ForestSpawner:
			#building_rects.append_array(_object_rects(node, root))
	#var size := Vector2.ONE * Constants.tile_size
	#var back_xform := _to_root(back, root)
	#for cell in back.get_used_cells():
		#var pos := back_xform * back.map_to_local(cell)
		#var layers: Array[String] = []
		#for layer in tile_layers:
			#if layer.get_cell_source_id(layer.local_to_map(_to_root(layer, root).affine_inverse() * pos)) != -1:
				#layers.append(String(layer.name))
		#var map_cell := SnapshotActions.get_cell_from_pos(pos)
		#var area := Rect2(Vector2(map_cell) * Constants.tile_size, size)
		#map[map_cell] = {
			#"terrain": _terrain_name(back, cell),
			#"layers": layers,
			#"building": building_rects.any(func(rect: Rect2) -> bool: return rect.intersects(area)),
			#"reserved": reserved_rects.any(func(rect: Rect2) -> bool: return rect.intersects(area)),
		#}
	#return map
#
#
#func seed_levels() -> void:
	#if OS.is_debug_build() and DevMenus.dev_seed != 0:
		#GameState.world_seed = DevMenus.dev_seed
	#else:
		#GameState.world_seed = randi()
	#print("[MapManager] world_seed: %d" % GameState.world_seed)
	#for level_id: String in maps:
		#var snapshot: Dictionary = {}
		#GameState.snapshots[level_id] = snapshot
		#var map: Dictionary = maps[level_id]
		#for cell: Vector2i in map:
			#if String(CursorActions.TILLED_LAYER) in map[cell]["layers"]:
				#snapshot[cell] = {SnapshotActions.SOIL: {"watered": false}}
	#SnapshotActions.spawn_nature(true)
#
#
#func _terrain_name(layer: TileMapLayer, cell: Vector2i) -> String:
	#var data := layer.get_cell_tile_data(cell)
	#if data == null or data.terrain < 0:
		#return ""
	#return layer.tile_set.get_terrain_name(data.terrain_set, data.terrain)
#
#
#func _building_rects(building: Building, root: Node) -> Array[Rect2]:
	#var rects: Array[Rect2] = []
	#for shape_node in [building.footprint_shape, building.door_shape]:
		#var rect_shape := (shape_node.shape if shape_node != null else null) as RectangleShape2D
		#if rect_shape == null:
			#continue
		#var rect: Rect2 = _to_root(shape_node, root) * Rect2(-rect_shape.size * 0.5, rect_shape.size)
		#if rect.has_area():
			#rects.append(rect)
	#return rects
#
#
#func _large_tile_rects(layer: TileMapLayer, root: Node) -> Array[Rect2]:
	#var rects: Array[Rect2] = []
	#var xform := _to_root(layer, root)
	#for cell in layer.get_used_cells():
		#var source := layer.tile_set.get_source(layer.get_cell_source_id(cell)) as TileSetAtlasSource
		#if source == null or source.get_tile_size_in_atlas(layer.get_cell_atlas_coords(cell)) == Vector2i.ONE:
			#continue
		#var data := layer.get_cell_tile_data(cell)
		#var center := layer.map_to_local(cell)
		#for physics_layer in layer.tile_set.get_physics_layers_count():
			#for i in data.get_collision_polygons_count(physics_layer):
				#var points := data.get_collision_polygon_points(physics_layer, i)
				#var rect := Rect2(points[0], Vector2.ZERO)
				#for point in points:
					#rect = rect.expand(point)
				#rect.position += center
				#rects.append(xform * rect)
	#return rects
#
#
#func _trigger_rects(trigger: LocationTrigger, root: Node) -> Array[Rect2]:
	#var rects: Array[Rect2] = []
	#for shape_node: CollisionShape2D in trigger.find_children("*", "CollisionShape2D", true, false):
		#if shape_node.shape != null:
			#rects.append(_to_root(shape_node, root) * shape_node.shape.get_rect())
	#return rects
#
#
#func _arrival_rect(node: Node2D, root: Node) -> Rect2:
	#return Rect2(_to_root(node, root).origin, Vector2.ZERO).grow(Constants.tile_size)
#
#
#func _object_rects(object: WorldObject, root: Node) -> Array[Rect2]:
	#var rects: Array[Rect2] = []
	#var shape_node := object.get_node_or_null(^"StaticBody2D/CollisionShape2D") as CollisionShape2D
	#var rect_shape := (shape_node.shape if shape_node != null else null) as RectangleShape2D
	#if rect_shape == null:
		#return rects
	#var rect: Rect2 = _to_root(shape_node, root) * Rect2(-rect_shape.size * 0.5, rect_shape.size)
	#if rect.has_area():
		#rects.append(rect)
	#return rects
#
#
#func _to_root(node: Node, root: Node) -> Transform2D:
	#var xform := Transform2D.IDENTITY
	#while node != null and node != root:
		#if node is Node2D:
			#xform = (node as Node2D).transform * xform
		#node = node.get_parent()
	#return xform

class_name BaseLevel extends Node2D

const LOCATION_TRIGGER := preload("res://helpers/location_trigger/location_trigger.tscn")

@export var level_id: StringName
@export var level_key: DataTypes.Levels

@onready var camera_component: Camera = $CameraComponent

@export var camera_zoom: Vector2 = Vector2(3, 3)

@export var is_radiant: bool

@export var dialogue_resource: DialogueResource
@export var camera_land_inset := 1
const LIGHTING_COLORS := {
	GameState.BaseLighting.Day: Color("#ffffff"),
	GameState.BaseLighting.Dusk: Color("#e8846c"),
	GameState.BaseLighting.Night: Color("#2a3658"),
}
const LIGHTING_FADE_SECONDS := 5.0

var interface: CanvasLayer

@onready var dev_info: CanvasLayer = $DevInfo
@onready var target_label: Label = $DevInfo/TargetLabel
@onready var canvas_modulate: CanvasModulate = %CanvasModulate

var _lighting_tween: Tween

func _ready() -> void :
	camera_component.zoom = camera_zoom
	limit_camera_to_land()
	setup_portals()
	SessionState.cinematic_stack_size = 0

	interface = load("res://globals/ui_manager/ui_manager.tscn").instantiate()
	add_child(interface)
	dev_info.visible = false
	if OS.is_debug_build():
		get_tree().process_frame.connect(update_dev_info)
	if not TimeManager.is_running:
		TimeManager.start_time_advance()
	canvas_modulate.color = LIGHTING_COLORS[GameState.base_lighting]
	GameState.lighting_changed.connect(_on_lighting_changed)
#
	#if not has_interface:
		#interface.hud.hide()
	_enter()

func _enter() -> void:
	if level_id.is_empty():
		return
	#restore_snapshot_tiles()
	#restore_snapshot_objects()
	#TimeManager.day_passed.connect(_on_day_passed)


func setup_portals() -> void:
	var portals: Dictionary = FarmPos.farmable_maps.get(String(level_id), {}).get("portals", {})
	for portal_name: String in portals:
		var portal: Dictionary = portals[portal_name]
		var area := Rect2i(portal["cells"][0], Vector2i.ONE)
		for cell: Vector2i in portal["cells"]:
			area = area.merge(Rect2i(cell, Vector2i.ONE))
		var shape := RectangleShape2D.new()
		shape.size = Vector2(area.size) * Constants.tile_size
		var trigger: LocationTrigger = LOCATION_TRIGGER.instantiate()
		trigger.name = portal_name
		trigger.target_scene = FarmPos.farmable_maps[portal["to_level"]]["scene"]
		trigger.target_spawn = portal["to_portal"]
		trigger.position = Vector2(area.position) * Constants.tile_size + shape.size / 2.0
		trigger.get_node(^"CollisionShape2D").shape = shape
		add_child(trigger)
		var spawn := SpawnPoint.new()
		spawn.name = portal_name + "_spawn"
		spawn.spawn_id = portal_name
		spawn.position = (Vector2(portal["spawn_cell"]) + Vector2(0.5, 0.5)) * Constants.tile_size
		add_child(spawn)


func _on_day_passed(_day: int) -> void:
	restore_snapshot_objects()


func restore_snapshot_tiles() -> void:
	var tilled := get_node_or_null(^"Tilemap/TilledSoil") as TileMapLayer
	var watered := get_node_or_null(^"Tilemap/WateredSoil") as WateredSoilLayer
	if tilled == null or watered == null:
		return
	tilled.clear()
	var soil_cells := SnapshotActions.cells_with(SnapshotActions.SOIL, level_id)
	tilled.set_cells_terrain_connect(soil_cells, DataTypes.SOIL_TERRAIN_SET, DataTypes.SoilTerrains.TilledDirt, true)
	for cell in soil_cells:
		if SnapshotActions.get_slot(cell, SnapshotActions.SOIL, level_id).get("watered", false):
			watered.water_cell(cell, tilled)


func restore_snapshot_objects() -> void:
	var occupied := {}
	for node in get_tree().get_nodes_in_group(&"object"):
		if node is not NatureSpawner:
			occupied[SnapshotActions.get_cell_from_pos(node.global_position)] = true
	for cell: Vector2i in SnapshotActions.cells_with(SnapshotActions.OBJECT, level_id):
		var id: String = SnapshotActions.get_slot(cell, SnapshotActions.OBJECT, level_id).get("id", "")
		if id.is_empty() or occupied.has(cell):
			continue
		var object := WorldObjectDB.create(id)
		if object == null:
			continue
		object.position = SnapshotActions.get_pos_from_cell(cell)
		if object.data.initial_scale != Vector2.ZERO:
			object.scale = object.data.initial_scale
		add_child(object)


func _on_lighting_changed() -> void:
	if _lighting_tween != null:
		_lighting_tween.kill()
	_lighting_tween = create_tween()
	_lighting_tween.tween_property(canvas_modulate, ^"color", LIGHTING_COLORS[GameState.base_lighting], LIGHTING_FADE_SECONDS)

func limit_camera_to_land() -> void:
	var land := get_node_or_null(^"Tilemap/Land") as TileMapLayer
	if land == null:
		land = get_node_or_null(^"Tilemap/Back") as TileMapLayer
	if land == null or land.tile_set == null:
		return
	var used := land.get_used_rect().grow(-camera_land_inset)
	if used.size.x <= 0 or used.size.y <= 0:
		return
	var half := Vector2(land.tile_set.tile_size) / 2.0
	var top_left := land.to_global(land.map_to_local(used.position) - half)
	var bottom_right := land.to_global(land.map_to_local(used.end) - half)
	camera_component.limit_left = floori(top_left.x)
	camera_component.limit_top = floori(top_left.y)
	camera_component.limit_right = ceili(bottom_right.x)
	camera_component.limit_bottom = ceili(bottom_right.y)

func update_dev_info() -> void:
	dev_info.visible = DevMenus.show_target_info
	if not dev_info.visible:
		return
	var layers: Array = SessionState.target_dict["layers"]
	var layers_text: String = ", ".join(PackedStringArray(layers)) if not layers.is_empty() else "-"
	var tile = SessionState.target_dict["tile"]
	var terrain: String = SessionState.target_dict["terrain"]
	var target_object = SessionState.target_dict["object"]
	var object_name: String = String(target_object.data.name) if is_instance_valid(target_object) else "-"
	var target_building = SessionState.target_dict["building"]
	var building_name: String = target_building.name if is_instance_valid(target_building) else "-"
	var door_name: String = "yes" if CursorActions.is_at_door() else "-"
	target_label.text = "layers: %s\ntile: %s\nterrain: %s\nobject: %s\nbuilding: %s\ndoor: %s" % [layers_text, tile if tile else "-", terrain if terrain else "-", object_name, building_name, door_name]

func dialogue(key: String) -> void :
	SignalBus.request_dialogue(dialogue_resource, key)

func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		move_child(get_node(^"HomeSteader"), -1)

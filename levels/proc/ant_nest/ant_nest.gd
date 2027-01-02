extends BaseLevel

const Generator := preload("res://levels/proc/ant_nest/ant_nest_generator.gd")
const Trail := preload("res://levels/proc/ant_nest/ant_trail.gd")
const Kind := Generator.Kind

const DEC_PROPS := 12
const MINES := 13
const MINERALS := 14
const LARVA := 15

const TERRAIN_SET := 0
const SOIL := 8
const MOLD := 9
const FLESH := 10

const UNDERGROUND_COLOR := Color(0.6, 0.52, 0.55)

@export var nest_seed := 0
@export var map_size := Vector2i(88, 84)
@export var chamber_count := 13
@export var ants_per_chamber := 2
@export var ant_scene: PackedScene
@export var worker_texture: Texture2D
@export var queen_texture: Texture2D
@export var cargo_texture: Texture2D
@export var glow_texture: Texture2D

@onready var back: TileMapLayer = $Tilemap/Back
@onready var trail_soil: TileMapLayer = $Tilemap/TrailSoil
@onready var patches: TileMapLayer = $Tilemap/Patches
@onready var walls: TileMapLayer = $Tilemap/Building
@onready var props: TileMapLayer = $Tilemap/Front
@onready var navigation: NavigationRegion2D = $Navigation
@onready var creatures: Node2D = $Creatures
@onready var lights: Node2D = $Lights
@onready var player: Node2D = $HomeSteader

var nest := Generator.new()
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	var used_seed := nest_seed if nest_seed != 0 else randi_range(1, 999999)
	rng.seed = used_seed
	nest.generate(map_size, chamber_count, used_seed)
	print("ant nest seed: ", used_seed)
	_paint_floor()
	_paint_walls()
	_paint_trail()
	_bake_navigation()
	for chamber in nest.chambers:
		_furnish(chamber)
	_march_workers()
	player.position = _to_world(nest.entrance.center)
	super()
	canvas_modulate.color = UNDERGROUND_COLOR


func _on_lighting_changed() -> void:
	pass


func _unhandled_key_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_action_pressed(&"ui_select"):
		get_tree().reload_current_scene()


func _paint_floor() -> void:
	for y in map_size.y:
		for x in map_size.x:
			back.set_cell(Vector2i(x, y), MINES, Vector2i(41 + x % 3, 47 + y % 3))


func _paint_walls() -> void:
	for y in map_size.y:
		for x in map_size.x:
			var cell := Vector2i(x, y)
			if not _is_floor(cell):
				walls.set_cell(cell, MINES, _wall_tile(cell))


func _wall_tile(cell: Vector2i) -> Vector2i:
	var open_left := _is_floor(cell + Vector2i.LEFT)
	var open_right := _is_floor(cell + Vector2i.RIGHT)
	var column := 1 + posmod(cell.x * 7 + cell.y * 3, 4)
	if open_left:
		column = 0
	elif open_right:
		column = 5
	var depth := _face_depth(cell)
	if depth > 0:
		return Vector2i(column, 29 - depth if depth < Generator.FACE_HEIGHT else 25)
	if _is_floor(cell + Vector2i.UP):
		return Vector2i(column, 20)
	var side_row := 21 + cell.y % 4
	if open_left:
		return Vector2i(0, side_row)
	if open_right:
		return Vector2i(5, side_row)
	var face_right := _face_depth(cell + Vector2i.RIGHT)
	if face_right > 0:
		return Vector2i(6, _inner_row(face_right))
	var face_left := _face_depth(cell + Vector2i.LEFT)
	if face_left > 0:
		return Vector2i(11, _inner_row(face_left))
	if _is_floor(cell + Vector2i(1, -1)):
		return Vector2i(6, 28)
	if _is_floor(cell + Vector2i(-1, -1)):
		return Vector2i(11, 28)
	return Vector2i(2, 22)


func _inner_row(depth: int) -> int:
	return 20 if depth == Generator.FACE_HEIGHT else 24 - depth


func _face_depth(cell: Vector2i) -> int:
	if _is_floor(cell):
		return 0
	for depth in range(1, Generator.FACE_HEIGHT + 1):
		if _is_floor(cell + Vector2i.DOWN * depth):
			return depth
	return 0


func _paint_trail() -> void:
	var cells: Dictionary[Vector2i, bool] = {}
	for point in nest.path_to_entrance(nest.queen):
		for offset: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
			cells[Vector2i((point - Vector2(0.5, 0.5)).floor()) + offset] = true
	_paint_patch(trail_soil, cells, SOIL)


func _paint_patch(layer: TileMapLayer, cells: Dictionary[Vector2i, bool], terrain: int) -> void:
	var kept: Dictionary[Vector2i, bool] = {}
	for cell in cells:
		var block := [cell, cell + Vector2i.RIGHT, cell + Vector2i.DOWN, cell + Vector2i.ONE]
		if block.all(func(c: Vector2i) -> bool: return cells.has(c) and _is_floor(c)):
			for c: Vector2i in block:
				kept[c] = true
	layer.set_cells_terrain_connect(kept.keys(), TERRAIN_SET, terrain, true)


func _bake_navigation() -> void:
	var polygon := NavigationPolygon.new()
	polygon.agent_radius = 9.0
	var source := NavigationMeshSourceGeometryData2D.new()
	var tile := Vector2(Constants.tile_size, Constants.tile_size)
	for y in map_size.y:
		var start := -1
		for x in map_size.x + 1:
			var open := _is_floor(Vector2i(x, y))
			if open and start < 0:
				start = x
			elif not open and start >= 0:
				var from := Vector2(start, y) * tile
				var to := Vector2(x, y + 1) * tile
				source.add_traversable_outline(PackedVector2Array([from, Vector2(to.x, from.y), to, Vector2(from.x, to.y)]))
				start = -1
	NavigationServer2D.bake_from_source_geometry_data(polygon, source)
	navigation.navigation_polygon = polygon


func _furnish(chamber: Generator.Chamber) -> void:
	match chamber.kind:
		Kind.ENTRANCE:
			_furnish_entrance(chamber)
		Kind.QUEEN:
			_furnish_queen(chamber)
		Kind.NURSERY:
			_patch_under(chamber, FLESH, 0.8)
			_lay_larvae(chamber, 0.0, 0.8)
			_glow(chamber.center, Color(1.0, 0.62, 0.38), 0.75, 1.6)
			_spawn_ants(chamber, ants_per_chamber + 1)
		Kind.FUNGUS:
			_furnish_fungus(chamber)
		Kind.GRANARY:
			_scatter(chamber, 0.3, 0.9, MINERALS, [
				Vector2i(10, 8), Vector2i(11, 8), Vector2i(10, 9), Vector2i(11, 9), Vector2i(12, 8), Vector2i(13, 8)])
			_glow(chamber.center, Color(0.95, 0.8, 0.45), 0.5, 1.4)
			_spawn_ants(chamber, ants_per_chamber)
		Kind.CRYSTAL:
			_put(chamber.center, MINERALS, Vector2i(5, 8))
			_scatter(chamber, 0.2, 0.95, MINERALS, [
				Vector2i(0, 8), Vector2i(1, 8), Vector2i(2, 8), Vector2i(3, 8), Vector2i(4, 8), Vector2i(0, 9), Vector2i(1, 9), Vector2i(4, 9)])
			_glow(chamber.center, Color(0.35, 0.85, 1.0), 1.1, 1.8)
		Kind.MIDDEN:
			_patch_under(chamber, SOIL, 0.85)
			_scatter_pairs(chamber, 0.24, [Vector2i(14, 30), Vector2i(18, 30), Vector2i(20, 30), Vector2i(22, 30), Vector2i(24, 30)])
			_glow(chamber.center, Color(0.6, 0.75, 0.55), 0.4, 1.3)
			_spawn_ants(chamber, 1)


func _furnish_entrance(chamber: Generator.Chamber) -> void:
	var foot := Vector2i(chamber.center)
	while _is_floor(foot + Vector2i.UP):
		foot += Vector2i.UP
	props.set_cell(foot, MINES, Vector2i(60, 9))
	_scatter(chamber, 0.12, 1.0, MINERALS, [Vector2i(5, 4), Vector2i(7, 5), Vector2i(10, 6), Vector2i(11, 7)])
	_glow(Vector2(foot) + Vector2(0.5, 1.0), Color(0.75, 0.88, 1.0), 1.2, 2.2)


func _furnish_queen(chamber: Generator.Chamber) -> void:
	_patch_under(chamber, FLESH, 0.9)
	_lay_larvae(chamber, 0.55, 0.95)
	_glow(chamber.center, Color(1.0, 0.38, 0.3), 1.2, 2.8)
	var queen := _spawn_ant(chamber.center)
	queen.name = "Queen"
	queen.scale = Vector2(5, 5)
	queen.max_speed = 14
	queen.get_node(^"Sprite").texture = queen_texture
	queen.get_node(^"Health").hit_points = 60
	queen.get_node(^"StateMachine/WanderingState").speed = 8.0
	_spawn_ants(chamber, ants_per_chamber * 2)


func _lay_larvae(chamber: Generator.Chamber, from: float, to: float) -> void:
	for cell in chamber.cells:
		var ring := _ring(chamber, cell)
		if (cell.x + cell.y) % 2 == 0 and ring >= from and ring <= to and rng.randf() < 0.8:
			var flip := TileSetAtlasSource.TRANSFORM_FLIP_H if rng.randf() < 0.5 else 0
			props.set_cell(cell, LARVA, Vector2i(3, 8), flip)


func _furnish_fungus(chamber: Generator.Chamber) -> void:
	_patch_under(chamber, MOLD, 0.95)
	var purple := rng.randf() < 0.5
	var crop := Vector2i(14, 10) if purple else Vector2i(12, 11)
	for cell in chamber.cells:
		if cell.y % 2 == 0 and _ring(chamber, cell) < 0.85 and rng.randf() < 0.8:
			props.set_cell(cell, MINERALS, crop + Vector2i(rng.randi() % 2, 0))
	var color := Color(0.75, 0.45, 1.0) if purple else Color(0.35, 1.0, 0.75)
	_glow(chamber.center, color, 0.95, 1.8)
	_spawn_ants(chamber, ants_per_chamber)


func _patch_under(chamber: Generator.Chamber, terrain: int, reach: float) -> void:
	var cells: Dictionary[Vector2i, bool] = {}
	for cell in chamber.cells:
		if _ring(chamber, cell) <= reach:
			cells[cell] = true
	_paint_patch(patches, cells, terrain)


func _scatter(chamber: Generator.Chamber, chance: float, reach: float, source: int, tiles: Array[Vector2i]) -> void:
	for cell in chamber.cells:
		if _ring(chamber, cell) <= reach and rng.randf() < chance and props.get_cell_source_id(cell) < 0:
			props.set_cell(cell, source, tiles[rng.randi() % tiles.size()])


func _scatter_pairs(chamber: Generator.Chamber, chance: float, tiles: Array[Vector2i]) -> void:
	for cell in chamber.cells:
		var next := cell + Vector2i.RIGHT
		if not _is_floor(next) or rng.randf() >= chance:
			continue
		if props.get_cell_source_id(cell) >= 0 or props.get_cell_source_id(next) >= 0:
			continue
		var tile := tiles[rng.randi() % tiles.size()]
		props.set_cell(cell, DEC_PROPS, tile)
		props.set_cell(next, DEC_PROPS, tile + Vector2i.RIGHT)


func _put(center: Vector2, source: int, tile: Vector2i) -> void:
	props.set_cell(Vector2i(center), source, tile)


func _glow(center: Vector2, color: Color, energy: float, spread: float) -> void:
	var light := PointLight2D.new()
	light.texture = glow_texture
	light.color = color
	light.energy = energy
	light.texture_scale = spread
	light.position = _to_world(center)
	lights.add_child(light)


func _spawn_ants(chamber: Generator.Chamber, amount: int) -> void:
	for i in amount:
		var cell := chamber.cells[rng.randi() % chamber.cells.size()]
		_spawn_ant(Vector2(cell) + Vector2(0.5, 0.5))


func _spawn_ant(at: Vector2) -> Zombie:
	var ant: Zombie = ant_scene.instantiate()
	ant.position = _to_world(at)
	creatures.add_child(ant)
	return ant


func _march_workers() -> void:
	for chamber in nest.chambers:
		if chamber.kind != Kind.GRANARY and chamber.kind != Kind.QUEEN:
			continue
		var trail := Trail.new()
		trail.curve = Curve2D.new()
		var path := nest.path_to_entrance(chamber)
		path.reverse()
		for point in path:
			trail.curve.add_point(_to_world(point))
		trail.texture = worker_texture
		trail.cargo_texture = cargo_texture
		creatures.add_child(trail)


func _ring(chamber: Generator.Chamber, cell: Vector2i) -> float:
	return ((Vector2(cell) + Vector2(0.5, 0.5) - chamber.center) / chamber.radius).length()


func _is_floor(cell: Vector2i) -> bool:
	return nest.floor_cells.has(cell)


func _to_world(point: Vector2) -> Vector2:
	return point * Constants.tile_size

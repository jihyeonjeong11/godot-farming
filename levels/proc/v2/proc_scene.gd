extends Node2D

const VOID := -7
const FLOOR := -1

@export var map_width := 4800
@export var map_height := 4800
@export var cell_px := 4
@export var map_seed := 0

@export_group("Walker")
@export_range(1, 16) var walkers := 2
@export_range(1, 3000) var steps := 750
@export_range(1.0, 10.0) var brush_radius := 4.0
@export_range(0, 60) var center_radius := 0
@export_range(0.0, 100.0) var bias_chance := 6.0
@export_range(0, 40) var margin := 12

var grid_map_w: int
var grid_map_h: int
var grid_map: PackedInt32Array
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	generate(map_seed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_select"):
		generate(0)

func generate(seed_value: int) -> void:
	rng.seed = seed_value if seed_value != 0 else randi()
	print("map_seed: ", rng.seed)
	grid_map_w = map_width / 32
	grid_map_h = map_height / 32
	grid_map = PackedInt32Array()
	grid_map.resize(grid_map_w * grid_map_h)
	grid_map.fill(VOID)
	carve_forest()
	queue_redraw()

func carve_forest() -> void:
	var start := Vector2(grid_map_w / 2, grid_map_h / 2)
	if center_radius > 0:
		set_disk(start, center_radius, FLOOR)
	var radius := brush_radius
	var direction_step := 360 / walkers
	for i in walkers:
		var walker := start
		for j in steps:
			set_disk(walker, radius, FLOOR)
			var dir := float(rng.randi_range(0, 360))
			if chance(bias_chance):
				dir = i * direction_step
			var step := Vector2(cos(deg_to_rad(dir)), -sin(deg_to_rad(dir))) * radius
			walker += step
			if walker.x < radius + margin or walker.x > grid_map_w - radius - margin:
				walker.x -= step.x
			if walker.y < radius + margin or walker.y > grid_map_h - radius - margin:
				walker.y -= step.y

func set_disk(center: Vector2, r: float, value: int) -> void:
	for x in range(floori(center.x - r), ceili(center.x + r) + 1):
		for y in range(floori(center.y - r), ceili(center.y + r) + 1):
			if x < 0 or y < 0 or x >= grid_map_w or y >= grid_map_h:
				continue
			if Vector2(x, y).distance_to(center) <= r:
				grid_map[y * grid_map_w + x] = value

func chance(percent: float) -> bool:
	return rng.randf() * 100.0 <= percent

func get_cell(x: int, y: int) -> int:
	return grid_map[y * grid_map_w + x]

func _draw() -> void:
	var c := Vector2(cell_px, cell_px)
	draw_rect(Rect2(Vector2.ZERO, Vector2(grid_map_w, grid_map_h) * c), Color("#1f3a24"))
	for y in grid_map_h:
		for x in grid_map_w:
			if get_cell(x, y) == FLOOR:
				draw_rect(Rect2(Vector2(x, y) * c, c), Color("#b8a477"))

extends Node2D

enum TileType {
	Hill,
	Ground
}

@export var width: int = 100
@export var height: int = 100
@export var tile_size: int = 32

const GROUND_COLOR: Color = Color.DARK_OLIVE_GREEN
const HILL_COLOR: Color = Color.MAROON
const LINE_COLOR: Color = Color.BLACK
# grid -1: hill 0: ground
var grid: Dictionary = {}
# var grid_interactables: 농사+건물 등으로

var generator_start_x = width / 2
var generator_start_y = height / 2


var directions: int = 8
var walker_amounts: int = 10

func _ready() -> void:
	#seed(891117)
	for col in height:
		for row in width:
			var pos = Vector2i(row, col)
			grid[pos] = TileType.Hill
	_ground()
	# 강, 도로 -> 근데 다른 맵이랑 연결성이 필요할수도
	# 물웅덩이 -> 이건 가능할만함
	# 건물 프리팹
	# 데코
	# 오토타일링
	# 컬리전
	# 연결통로 만들기
	# 연결통로에 portal 깔기
	queue_redraw()
	
	var camera := Camera2D.new()
	camera.position = Vector2(width, height) * tile_size / 2
	add_child(camera)
	camera.make_current()
	
func _ground() -> void:
	var radius := 1
	var steps := 200
	var margin := 1
	var angle_step := TAU / directions      # 45도 (라디안)

	for i in directions:
		var walker := Vector2(generator_start_x, generator_start_y)

		for step in steps:
			_carve_disk(Vector2i(walker.round()), radius)

			var dir := deg_to_rad(randi_range(0, 360))
			if randf() < 0.06:
				dir = i * angle_step

			var move := Vector2.from_angle(dir) * radius
			walker += move

			var limit := radius + margin
			if walker.x < limit or walker.x > width - 1 - limit:
				walker.x -= move.x
			if walker.y < limit or walker.y > height - 1 - limit:
				walker.y -= move.y
	
	
	
	
func _carve_disk(center: Vector2i, r: int) -> void:
	for x in range(center.x - r, center.x + r + 1):
		for y in range(center.y -r, center.y + r + 1):
			var cell := Vector2i(x,y)
			if grid.has(cell) and Vector2(cell - center).length() <= r:
				grid[cell] = TileType.Ground
	
func _draw() -> void:
	if grid.is_empty():
		return
		
	for pos: Vector2i in grid:
		var rect = Rect2(pos * tile_size, Vector2i(tile_size, tile_size))
		
		var color = GROUND_COLOR
		if grid[pos] == TileType.Hill:
			color = HILL_COLOR
		elif grid[pos] == TileType.Ground:
			color = GROUND_COLOR
		draw_rect(rect, color, true)
		#draw_rect(rect, LINE_COLOR, false, 1.0)

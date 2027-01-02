extends Path2D

const FRAMES := 3
const FRAME_SECONDS := 0.12

@export var texture: Texture2D
@export var cargo_texture: Texture2D
@export var speed := 42.0
@export var spacing := 76.0

var _carriers: Array[PathFollow2D] = []
var _time := 0.0


func _ready() -> void:
	y_sort_enabled = true
	var length := curve.get_baked_length()
	for i in floori(length / spacing):
		_add_carrier(i * spacing, i % 2 == 0)


func _process(delta: float) -> void:
	_time += delta
	var frame := int(_time / FRAME_SECONDS) % FRAMES
	for carrier in _carriers:
		var previous := carrier.position
		carrier.progress += speed * delta * (1.0 if carrier.get_meta(&"homeward") else -1.0)
		var step := carrier.position - previous
		if step.length() > speed:
			continue
		var ant: Sprite2D = carrier.get_child(0)
		ant.frame_coords = Vector2i(frame, _facing_row(step, ant.frame_coords.y))


func _add_carrier(progress: float, homeward: bool) -> void:
	var carrier := PathFollow2D.new()
	carrier.rotates = false
	carrier.set_meta(&"homeward", homeward)
	add_child(carrier)
	carrier.progress = progress
	var ant := Sprite2D.new()
	ant.texture = texture
	ant.hframes = FRAMES
	ant.vframes = 8
	ant.position = Vector2(-7, -9) if homeward else Vector2(7, 6)
	carrier.add_child(ant)
	if homeward and cargo_texture != null:
		var cargo := Sprite2D.new()
		cargo.texture = cargo_texture
		cargo.scale = Vector2(0.5, 0.5)
		cargo.position = Vector2(0, -7)
		ant.add_child(cargo)
	_carriers.append(carrier)


func _facing_row(step: Vector2, current: int) -> int:
	if step.is_zero_approx():
		return current
	if absf(step.x) > absf(step.y):
		return 1 if step.x < 0.0 else 2
	return 0 if step.y > 0.0 else 3

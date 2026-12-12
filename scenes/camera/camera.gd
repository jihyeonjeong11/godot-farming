class_name Camera extends Camera2D

signal shook()

const SHAKE_DECAY = 0.4
const SHAKE_MAX_OFFSET = Vector2(48.0, 48.0)

@export var target: Node2D
@export var follow_offset := Vector2(0, -12)

@export var level_y = 100
@export var level_x = 100

var base_trauma: float = 0
var trauma: float = 0
var trauma_power: int = 2


func _ready() -> void:
	make_current()
	get_level_size()
	if is_instance_valid(target):
		global_position = target.global_position + follow_offset
	randomize()
	reset_smoothing.call_deferred()

static func get_current() -> Camera:
	return Engine.get_main_loop().current_scene.get_viewport().get_camera_2d()

func _physics_process(delta: float) -> void:
	if is_instance_valid(target):
		global_position = target.global_position + follow_offset

	if trauma > 0:
		trauma = clamp(trauma - SHAKE_DECAY * delta, 0, 1)

	if has_trauma():
		_shake()
	elif offset != Vector2.ZERO:
		offset = Vector2.ZERO


func has_trauma() -> bool:
	return base_trauma > 0 or trauma > 0

func add_shake(amount: float) -> void:
	trauma = clamp(trauma + amount, 0, 0.5)
	if trauma > 0:
		shook.emit()

func add_small_shake() -> void:
	add_shake(0.25)

func add_medium_shake() -> void:
	add_shake(0.3)

func add_large_shake() -> void:
	add_shake(0.5)

func _shake() -> void:
	var amount = pow(base_trauma + trauma, trauma_power)
	offset.x = SHAKE_MAX_OFFSET.x * amount * randf_range(-1, 1)
	offset.y = SHAKE_MAX_OFFSET.y * amount * randf_range(-1, 1)


func get_level_size() -> void:
	pass

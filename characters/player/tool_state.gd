extends StateMachineState

signal finished()
@onready var tool_sprite: Sprite2D = $"../../Sprite/Tool"

const FRICTION: int = 800
const LUNGE_FORCE: int = 80


@export var animation_director: AnimationDirector

var seconds_remaining: float = 0.0


func _unhandled_input(event: InputEvent) -> void :
	if seconds_remaining <= 0.2 and event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		tool()


func _enter_state() -> void :
	var stack := GameState.get_selected_slot()
	if is_instance_valid(stack):
		tool_sprite.tool_index = tool_row(stack.item.tool_type)
	tool()


func tool_row(type: DataTypes.Tools) -> int:
	match type:
		DataTypes.Tools.AxeWood: return 0
		DataTypes.Tools.MineRock: return 1
		DataTypes.Tools.TillGround: return 2
		DataTypes.Tools.WaterCrops: return 3
	return 0


func _physics_process(delta: float) -> void :
	owner.velocity = owner.velocity.move_toward(Vector2.ZERO, FRICTION * delta)

	if seconds_remaining > 0:
		seconds_remaining -= delta
		if seconds_remaining <= 0:
			seconds_remaining = 0
			finished.emit()


func _exit_state() -> void :
	owner.velocity = Vector2.ZERO


func tool() -> void :
	seconds_remaining = 0.4


	var input_vector: Vector2 = Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")
	if input_vector.length() > 0:
		animation_director.direction = input_vector

	animation_director.play(&"tool/swing", true)

class_name HomeSteader extends CharacterBody


@onready var melee_state: StateMachineState = $StateMachine/MeleeState
@onready var tool_state: StateMachineState = $StateMachine/ToolState

var swinging := false
var armed := false
var carrying := false
var dead := false


func _after_ready() -> void:
	GameState.player_stat.health_depleted.connect(_on_health_depleted)

func _on_health_depleted() -> void:
	if dead:
		return
	dead = true
	swinging = false
	velocity = Vector2.ZERO
	animation_director.play("die")

func _on_moving_meleeing() -> void :
	state_machine.enter("melee_state")

func _on_melee_finished() -> void:
	state_machine.enter("moving_state")
	
func _on_moving_tool() -> void:
	state_machine.enter("tool_state")
		
func _on_tool_finished() -> void:
	var stack := GameState.get_selected_slot()
	if is_instance_valid(stack) and CursorActions.use_tool(stack.item):
		CursorActions.update_farm_tilemap()
	stack = GameState.get_selected_slot()
	if Input.is_action_pressed(&"hit") and is_instance_valid(stack) and stack.item.item_type == DataTypes.ItemType.Tool:
		tool_state._enter_state()
		return
	state_machine.enter("moving_state")

func _process(_delta: float) -> void:
	if SessionState.cursor_freeze == false:
		CursorActions.set_target_dict($CollisionShape2D.global_position)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	move_and_slide()

func _on_hit_box_attacked(attack_box: AttackBox) -> void:
	state_machine.enter("hurting_state")
	knockback = attack_box.get_knockback(self)
	StatActions.change_health(-attack_box.damage)
	var camera := Camera.get_current()
	if camera != null:
		camera.add_small_shake()


func _on_hurting_finished() -> void:
	if dead:
		return
	state_machine.enter("moving_state")

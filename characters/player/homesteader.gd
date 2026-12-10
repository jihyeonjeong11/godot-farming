class_name HomeSteader extends CharacterBody


@onready var tool_sprite: Sprite2D = $Sprite/Tool
@onready var melee_state: StateMachineState = $StateMachine/MeleeState

var swinging := false
var tool_index := 0
var armed := false
var carrying := false
var dead := false


func _after_ready() -> void:
	animation_director.animation_finished.connect(_on_animation_finished)
	GameState.player_stat.health_depleted.connect(_on_health_depleted)
	_set_tool(0)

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
		
func _on_moving_attacking() -> void :
	state_machine.enter("melee_state")

func swing() -> void:
	swinging = true
	velocity = Vector2.ZERO
	animation_director.play("tool/swing", true)

func _set_tool(index: int) -> void:
	tool_index = index
	tool_sprite.region_rect = Rect2(768, index * 32, 160, 32)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	move_and_slide()


func _prefix() -> String:
	if armed:
		return "range_"
	if carrying:
		return "carry_"
	return ""
	

func _on_animation_finished(animation_name: String) -> void:
	if animation_name == "tool/swing":
		swinging = false
		animation_director.play("idle")


func _on_hit_box_attacked(attack_box: AttackBox) -> void:
	state_machine.enter("hurting_state")
	knockback = attack_box.get_knockback(self)
	StatActions.change_health(-attack_box.damage)


func _on_hurting_finished() -> void:
	if dead:
		return
	state_machine.enter("moving_state")

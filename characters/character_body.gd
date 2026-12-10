class_name CharacterBody extends CharacterBody2D

@export var max_speed: int = 100
@export var acceleration: int = 500
@export var friction: int = 800
@export var speed_multiplier: float = 1.0

#
@export var state_machine: StateMachine
@export var navigation_agent: NavigationAgent2D
@export var animation_director: AnimationDirector
@export var initial_direction: Vector2 = Vector2.DOWN
@export var audio_stream_player: AudioStreamPlayer2D
@export var sprite: Sprite2D

#var watching_target: Node2D = null

# For Cutscene movement
# 스탯은 아래에서 따로 적용하고 여기서는 컷신 이동이기 때문에 고정값이라도 문제없으
#@export var max_speed: int = 100
#@export var acceleration: int = 500
#@export var friction: int = 800
#@export var speed_multiplier: float = 1.0

# character weapon
# but will i place this here?
var knockback: Vector2 = Vector2.ZERO

# will i keep it?
#var _is_jumping: bool = false


func _ready() -> void :
	if is_instance_valid(animation_director):
		animation_director.direction = initial_direction

	_after_ready()


func _after_ready() -> void :
	pass


func _physics_process(delta: float) -> void :
	process_knockback(delta)
	#if is_instance_valid(watching_target):
		#turn_to(watching_target, 0)
		

func process_knockback(delta: float) -> void :
	if knockback.length() > 0:
		velocity = knockback
		move_and_slide()
		knockback = knockback.move_toward(Vector2.ZERO, friction * delta)

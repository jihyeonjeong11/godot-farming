extends StateMachineState


signal finished()


const FRICTION: int = 800
const LUNGE_FORCE: int = 80


@export var attack_sound: AudioStream
@export var animation_director: AnimationDirector

var swinging := false


func _ready() -> void :
	animation_director.animation_finished.connect(_on_animation_finished)


func _enter_state() -> void :
	attack()


func _physics_process(delta: float) -> void :
	owner.velocity = owner.velocity.move_toward(Vector2.ZERO, FRICTION * delta)


func _on_animation_finished(_animation_name: String) -> void :
	if not swinging:
		return
	swinging = false
	finished.emit()


func _exit_state() -> void :
	swinging = false
	owner.velocity = Vector2.ZERO


func attack() -> void :
	SoundManager.play_sound_with_pitch(attack_sound, randf_range(0.8, 1.2))

	swinging = true


	var input_vector: Vector2 = Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")
	if input_vector.length() > 0:
		owner.velocity = input_vector * LUNGE_FORCE
		animation_director.direction = input_vector

	animation_director.play(&"melee/swing", true)

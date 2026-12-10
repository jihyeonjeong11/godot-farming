class_name AttackingState extends StateMachineState


signal finished()


@export var animation_director: AnimationDirector


func _enter_state() -> void:
	animation_director.play("attack")
	await animation_director.animation_finished
	animation_director.play("idle")
	finished.emit()
#
#extends StateMachineState
#
#
#signal finished()
#
#
#const FRICTION: int = 800
#const LUNGE_FORCE: int = 80
#
#
#@export var attack_sound: AudioStream
#@export var animation_director: AnimationDirector
#
#var combo: int = 0
#var seconds_remaining: float = 0.0
#
#
#func _unhandled_input(event: InputEvent) -> void :
	#if seconds_remaining <= 0.2 and event.is_action_pressed(&"ui_accept"):
		#get_viewport().set_input_as_handled()
		#attack()
#
#
#func _enter_state() -> void :
	#combo = 0
	#attack()
#
#
#func _physics_process(delta: float) -> void :
	#owner.velocity = owner.velocity.move_toward(Vector2.ZERO, FRICTION * delta)
#
	#if seconds_remaining > 0:
		#seconds_remaining -= delta
		#if seconds_remaining <= 0:
			#seconds_remaining = 0
			#finished.emit()
#
#
#func _exit_state() -> void :
	#owner.velocity = Vector2.ZERO
#
#
#func attack() -> void :
	#SoundManager.play_sound_with_pitch(attack_sound, randf_range(0.8, 1.2))
#
	#seconds_remaining = 0.4
#
#
	#var input_vector: Vector2 = Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")
	#if input_vector.length() > 0:
		#owner.velocity = input_vector * LUNGE_FORCE
		#animation_director.direction = input_vector
#
	#if combo % 2 == 0:
		#animation_director.play(&"attack_1", true)
	#else:
		#animation_director.play(&"attack_2", true)
#
	#combo += 1

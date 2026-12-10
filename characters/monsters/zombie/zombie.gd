class_name Zombie extends Monster

@export var attack_range: float = 24.0

@onready var player_detector: PlayerDetector = $AnimationDirector/PlayerDetector
@onready var attack_box: AttackBox = $AnimationDirector/AttackBox


func safe_move_and_slide(next_velocity: Vector2) -> Vector2:
	next_velocity = next_velocity * speed_multiplier
	velocity = next_velocity
	move_and_slide()
	return velocity


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if state_machine.current_state != $StateMachine/ChasingState:
		return
	var player := player_detector.player
	if player and player_detector.can_see_player and global_position.distance_to(player.global_position) < attack_range:
		animation_director.look_in_direction_of(player.global_position)
		state_machine.enter("attacking_state")


func _on_wandering_state_found_player() -> void:
	state_machine.enter("chasing_state")


func _on_chasing_state_lost_player() -> void:
	state_machine.enter("wandering_state")


func _on_attacking_state_entered() -> void:
	velocity = Vector2.ZERO
	attack_box.disabled = false


func _on_attacking_state_exited() -> void:
	attack_box.disabled = true


func _on_attacking_state_finished() -> void:
	state_machine.enter("chasing_state")

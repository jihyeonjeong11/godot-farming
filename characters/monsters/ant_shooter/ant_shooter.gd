class_name AntShooter extends Monster

@export var spit_range: float = 120.0

@onready var player_detector: PlayerDetector = $AnimationDirector/PlayerDetector


func safe_move_and_slide(next_velocity: Vector2) -> Vector2:
	next_velocity = next_velocity * speed_multiplier
	velocity = next_velocity
	move_and_slide()
	return velocity


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if state_machine.current_state != $StateMachine/ChasingState:
		return
	if is_player_in_spit_range():
		state_machine.enter("spitting_state")


func is_player_in_spit_range() -> bool:
	var player := player_detector.player
	return player != null and player_detector.can_see_player and global_position.distance_to(player.global_position) < spit_range


func _on_wandering_state_found_player() -> void:
	state_machine.enter("chasing_state")


func _on_chasing_state_lost_player() -> void:
	state_machine.enter("wandering_state")


func _on_spitting_state_finished() -> void:
	state_machine.enter("chasing_state")

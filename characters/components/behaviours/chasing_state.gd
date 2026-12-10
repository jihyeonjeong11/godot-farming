class_name ChasingState extends StateMachineState


signal lost_player()


@export var navigation_agent: NavigationAgent2D
@export var player_detector: PlayerDetector
@export var animation_director: AnimationDirector
@export var speed_multiplier: float = 3
@export var look_around_count: int = 3

var looking_around_count: int = -1
var timer: Timer = Timer.new()
var body


func _ready() -> void:
	body = owner
	add_child(timer)
	timer.timeout.connect(_on_timer_timout)


func _enter_state() -> void:
	looking_around_count = -1
	body.speed_multiplier = speed_multiplier


func _exit_state() -> void:
	body.speed_multiplier = 1


func _physics_process(_delta: float) -> void:
	navigation_agent.set_target_position(player_detector.last_known_player_position)

	
	if looking_around_count >= 0:
		if player_detector.can_see_player:
			looking_around_count = -1
		return


	if navigation_agent.is_navigation_finished():
		animation_director.play("idle")
		if look_around_count > 0:
			looking_around_count = look_around_count
			timer.start(1)
		else:
			lost_player.emit()
	else:
		var target_position: Vector2 = navigation_agent.get_next_path_position()

		var facing_direction: Vector2 = body.global_position.direction_to(target_position)
		var next_velocity: Vector2 = body.velocity.move_toward(facing_direction * body.max_speed, body.acceleration)
		next_velocity = await body.safe_move_and_slide(next_velocity)
		animation_director.direction = facing_direction.normalized()
		animation_director.play("walk" if next_velocity.length_squared() > 0 else "idle")


func _on_timer_timout() -> void:
	timer.stop()
	if looking_around_count == 0:
		lost_player.emit()
	else:
		looking_around_count -= 1
		animation_director.direction = animation_director.pick_random_direction()
		timer.start(1)

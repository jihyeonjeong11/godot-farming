class_name WanderingState extends StateMachineState


signal found_player()
signal started_moving()
signal started_waiting()


@export_flags_2d_physics var collision_mask: int = 16
@export var direction_count: int = 16
@export var animation_director: AnimationDirector
@export var player_detector: PlayerDetector
@export var navigation_agent: NavigationAgent2D
@export var wander_distance: float = 50.0
@export var min_seconds_to_wait: float = 1.5
@export var max_seconds_to_wait: float = 2.5
@export var speed: float = 100

var target_position: Vector2 = Vector2.ZERO
var is_moving: bool = false
var seconds_waiting: float = 4.0
var body
var ray: RayCast2D = RayCast2D.new()
var navigable_rect: Rect2


func _ready() -> void:
	body = owner
	add_child(ray)


func _enter_state() -> void:
	if is_instance_valid(animation_director):
		animation_director.play_default()
	ray.collision_mask = collision_mask
	ray.target_position = get_random_position()
	seconds_waiting = randf_range(0.1, max_seconds_to_wait)
	is_moving = false


func _physics_process(delta: float) -> void:
	ray.position = body.global_position
	if is_moving:
		var next_velocity: Vector2 = Vector2.ZERO
		if is_instance_valid(navigation_agent):
			if navigation_agent.is_navigation_finished():
				start_waiting()
				return
			else:
				target_position = navigation_agent.get_next_path_position()
		else:
			if body.global_position.distance_squared_to(target_position) < 5:
				start_waiting()
				return

		next_velocity = body.global_position.direction_to(target_position) * speed
		next_velocity = await body.safe_move_and_slide(next_velocity)
		if is_instance_valid(animation_director):
			animation_director.direction = next_velocity
			animation_director.play("walk" if next_velocity.length_squared() > 0 else "idle")
	else:
		if seconds_waiting > 0.0:
			seconds_waiting -= delta
		else:
			start_moving()

	if is_instance_valid(player_detector) and player_detector.can_see_player:
		found_player.emit()


func get_next_target_position() -> Vector2:
	if is_instance_valid(navigation_agent):
		return navigation_agent.target_position
	else:
		return target_position


func start_moving() -> void:
	var next_target: Vector2 = ray.global_position + ray.target_position
	var x: int = 0
	while x < 20 and (ray.is_colliding() or not is_point_navigable(next_target)):
		x += 1
		ray.target_position = ray.target_position.rotated(TAU / 8)


	if x == 20:
		start_waiting()
		return

	if is_instance_valid(navigation_agent):
		navigation_agent.target_position = next_target
	else:
		target_position = next_target

	started_moving.emit()
	is_moving = true


func start_waiting() -> void:
	is_moving = false
	body.velocity = Vector2.ZERO
	seconds_waiting = randf_range(min_seconds_to_wait, max_seconds_to_wait)
	ray.position = body.global_position
	ray.target_position = get_random_position()
	if is_instance_valid(animation_director):
		animation_director.play("idle")
	started_waiting.emit()


func get_random_position() -> Vector2:
	var distance: float = randf_range(wander_distance * 0.5, wander_distance)
	return (Vector2.DOWN * distance).rotated(TAU / direction_count * randi_range(0, direction_count))


func is_point_navigable(point: Vector2) -> bool:
	if not is_instance_valid(navigation_agent): return navigable_rect.has_point(point)

	if not NavigationServer2D.map_is_active(navigation_agent.get_navigation_map()): return true
	if NavigationServer2D.map_get_iteration_id(navigation_agent.get_navigation_map()) == 0: return false


	var closest_point: Vector2 = NavigationServer2D.map_get_closest_point(navigation_agent.get_navigation_map(), point)
	return closest_point.distance_squared_to(point) < 10

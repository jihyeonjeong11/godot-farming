@icon("./animation_director.svg")

class_name AnimationDirector extends Node2D



signal direction_changed(direction: Vector2)


signal animation_started(animation_name: String)


signal current_animation_changed(animation_name: String)


signal animation_finished(animation_name: String)



@export var animation_player: AnimationPlayer

@export var default_animation: String = "idle"

@export var direction: Vector2 = Vector2.ZERO:
	set(value):
		value = value.normalized()

		var next_animation: String = _get_raw_animation_name(current_animation, value)
		if is_instance_valid(animation_player) and next_animation != animation_player.assigned_animation:
			var animation_position: float = current_animation_position
			animation_player.play(next_animation)
			if animation_player.get_animation(next_animation).loop_mode != Animation.LOOP_NONE:
				seek(animation_position)

		if direction != value:
			rotation = value.angle()
			direction = value
			direction_changed.emit(direction)
	get:
		return direction


var speed_scale:
	set(value):
		animation_player.speed_scale = value
	get:
		return animation_player.speed_scale




var animations: Dictionary = {}


var current_animation: String


var current_animation_position: float:
	get:
		return animation_player.current_animation_position if animation_player.current_animation != "" else 0.0


var current_animation_length: float:
	get:
		return animation_player.current_animation_length if animation_player.current_animation != "" else 0.0


var is_looping: bool:
	get:
		if animation_player.has_animation(animation_player.current_animation):
			return animation_player.get_animation(animation_player.current_animation).loop_mode != Animation.LoopMode.LOOP_NONE
		else:
			return false


var _all_directions: Dictionary[String, Vector2] = {}


func _ready() -> void :
	_all_directions = {
		down_right = Vector2(1, 1).normalized(), 
		down_left = Vector2(-1, 1).normalized(), 
		up_right = Vector2(1, -1).normalized(), 
		up_left = Vector2(-1, -1).normalized(), 
		down = Vector2.DOWN, 
		left = Vector2.LEFT, 
		up = Vector2.UP, 
		right = Vector2.RIGHT
	}

	animation_player.animation_started.connect( func(anim):
		animation_started.emit(_get_animation_name_from_raw(anim))
	)
	animation_player.current_animation_changed.connect( func(anim):
		current_animation_changed.emit(_get_animation_name_from_raw(anim))
	)
	animation_player.animation_finished.connect( func(anim):
		animation_finished.emit(_get_animation_name_from_raw(anim))
	)


	for raw_animation_name in animation_player.get_animation_list():

		var details: Dictionary = _extract_raw_animation_details(raw_animation_name)
		if not animations.has(details.base_animation_name):
			animations[details.base_animation_name] = {}



		if details.suffix:
			var direction_for_suffix: Vector2 = _all_directions[details.suffix]
			animations[details.base_animation_name][direction_for_suffix] = raw_animation_name

		else:
			animations[details.base_animation_name][Vector2.ZERO] = raw_animation_name

	play_default()






func has_animation(animation_name: String) -> bool:
	return animations.has(animation_name)



func is_playing_animation(animation_name: String) -> bool:
	return current_animation == animation_name



func play(animation_name: String, restart_if_same_animation: bool = false) -> void :

	if not animation_player.has_animation(animation_name) and animation_player.has_animation("_%s" % animation_name):
		animation_name = "_%s" % animation_name

	if current_animation == animation_name and not restart_if_same_animation: return

	var next_animation: String = _get_raw_animation_name(animation_name, direction)
	if animation_player.has_animation(next_animation):
		animation_player.play(next_animation)
		current_animation = animation_name



func play_section_with_markers(animation_name: String, start: String, end: String) -> void :

	if not animation_player.has_animation(animation_name) and animation_player.has_animation("_%s" % animation_name):
		animation_name = "_%s" % animation_name

	var next_animation: String = _get_raw_animation_name(animation_name, direction)
	if animation_player.has_animation(next_animation):
		animation_player.play_section_with_markers(next_animation, start, end)
		current_animation = animation_name



func play_default() -> void :
	play(default_animation)



func seek(animation_position: float) -> void :
	if animation_player.get_animation(animation_player.current_animation).length > animation_position:
		animation_player.seek(animation_position, false, true)



func look_in_direction_of(next_position: Vector2) -> void :
	direction = owner.global_position.direction_to(next_position)



func look_in_direction_of_node(node: Node2D) -> void :
	if not is_instance_valid(node): return

	look_in_direction_of(node.global_position)


func pick_random_direction() -> Vector2:
	return _all_directions.values().pick_random()








func _get_animation_name_from_raw(raw_animation_name: String) -> String:
	var animation_name: String = raw_animation_name
	for d in _all_directions.keys():
		animation_name = animation_name.replace("_" + d, "")
	return animation_name



func _get_raw_animation_name(animation_name: String, direction: Vector2) -> String:
	var closest_direction: Vector2 = Vector2.ZERO
	var closest_distance: float = INF
	for available_direction in animations.get(animation_name, {}):
		var distance: float = direction.normalized().distance_squared_to(available_direction)
		if distance < closest_distance:
			closest_distance = distance
			closest_direction = available_direction

	return animations.get(animation_name, {}).get(closest_direction, animation_name)




func _extract_raw_animation_details(raw_animation_name: String) -> Dictionary:

	for available_direction in _all_directions.keys():
		if raw_animation_name.ends_with(available_direction):
			return {
				base_animation_name = raw_animation_name.replace("_" + available_direction, ""), 
				suffix = available_direction
			}


	return {
		base_animation_name = raw_animation_name, 
		suffix = ""
	}

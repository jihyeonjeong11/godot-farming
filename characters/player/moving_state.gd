extends StateMachineState


signal melee()
signal dodging()

@export var animation_director: AnimationDirector

@onready var player: HomeSteader = owner as HomeSteader

var input_vector: Vector2 = Vector2.ZERO
var small_ledge_seconds: float = 0.0

var can_move: bool = false


func _ready() -> void :
	pass
	#Events.game_paused.connect( func(): input_vector = Vector2.ZERO)
	#Events.inventory_opened.connect( func(): input_vector = Vector2.ZERO)
	#Events.dialogue_requested.connect( func(_resource, _title, _node): input_vector = Vector2.ZERO)
	TransitionManager.transition_finished.connect( func(): can_move = true)


func _unhandled_input(event: InputEvent) -> void :
	if SessionState.cinematic_stack_size > 0 or not can_move:
		input_vector = Vector2.ZERO
		return
	
	elif event.is_action_pressed(&"hit"):
		var stack = GameState.get_selected_slot()
		if is_instance_valid(stack):
			var type = stack.item.item_type
			if type == DataTypes.ItemType.Tool:
				pass
			if type == DataTypes.ItemType.Melee:
				melee.emit()
			if type == DataTypes.ItemType.Ranged:
				pass


	elif event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		input_vector = Vector2.ZERO
		# right click: object target is filled
		#if is_instance_valid(SessionState.nearest_actionable):
			#var actionable: Actionable = SessionState.nearest_actionable
			#animation_director.look_in_direction_of(actionable.get_look_at_position())
			#actionable.actioned.emit()

	elif event.is_action_pressed(&"ui_inventory"):
		get_viewport().set_input_as_handled()
		#Events.inventory_requested.emit(false)
		input_vector = Vector2.ZERO

	else:
		input_vector = Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")


func _enter_state() -> void :
	if SessionState.cinematic_stack_size == 0 and can_move:
		input_vector = Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")


func _physics_process(delta: float) -> void :
	if input_vector != Vector2.ZERO:
		animation_director.direction = input_vector
		player.velocity = player.velocity.move_toward(input_vector * player.max_speed, player.acceleration * delta)
		animation_director.play(&"walk")
	else:
		player.velocity = player.velocity.move_toward(Vector2.ZERO, player.friction * delta)
		animation_director.play(&"idle")

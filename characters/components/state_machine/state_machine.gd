@icon("./state_machine.svg")


class_name StateMachine extends Node



@export var default_state: StateMachineState


var current_state: StateMachineState


var previous_state: StateMachineState


var choose_default_state: Callable


var is_locked: bool = false


func _ready() -> void :

	for child in get_children():
		child.state_machine = self
		_disable_state(child)


	if not is_instance_valid(default_state):
		default_state = get_child(0)

	assert (is_instance_valid(default_state) and default_state is StateMachineState, "\"%s\" is not of type StateMachineState" % default_state)

	if choose_default_state.is_null():
		choose_default_state = func(): return default_state

	await owner.ready

	enter_default()



func has(possible_state) -> bool:
	if typeof(possible_state) == TYPE_STRING:
		possible_state = (possible_state as String).to_pascal_case()
		return get_node_or_null(possible_state) != null
	else:
		return get_children().has(possible_state)





func enter(next_state: Variant) -> void :
	if is_locked: return

	if typeof(next_state) == TYPE_STRING:
		next_state = (next_state as String).to_pascal_case()
		assert (has_node(next_state), "State machine is missing a \"%s\" state" % next_state)
		next_state = get_node(next_state)

	assert (next_state is StateMachineState, "\"%s\" is not of type StateMachineState" % next_state)

	if next_state == current_state:
		return

	previous_state = current_state
	if is_instance_valid(previous_state):
		await previous_state._exit_state()
		previous_state.on_exited.emit()
		_disable_state(previous_state)

	current_state = next_state
	_enable_state(current_state)
	current_state._enter_state()
	current_state.on_entered.emit()



func enter_previous() -> void :
	if is_instance_valid(previous_state):
		enter(previous_state)



func enter_default() -> void :
	enter(choose_default_state.call())






func _enable_state(target_state: StateMachineState) -> void :
	target_state.process_mode = Node.PROCESS_MODE_INHERIT



func _disable_state(target_state: StateMachineState) -> void :
	target_state.process_mode = PROCESS_MODE_DISABLED

extends StateMachineState


signal melee()
signal dodging()
signal tool()
signal range()

@export var animation_director: AnimationDirector
@export var reload_sound: AudioStream

@onready var player: HomeSteader = owner as HomeSteader
@onready var timer: Timer = $"../../Timer"

const FOOTSTEP_INTERVAL := 0.42
const FOOTSTEP = preload("uid://bhcyvr82bqnal")
const FOOTSTEP_GRASS = preload("uid://d2ytgjedd650g")
const FOOTSTEP_CONCRETE = preload("uid://igeuw168phye")
const FOOTSTEP_BY_TERRAIN := {
	"Grass": FOOTSTEP_GRASS,
	"Concrete": FOOTSTEP_CONCRETE,
	"Asphalt": FOOTSTEP_CONCRETE,
}

var input_vector: Vector2 = Vector2.ZERO
var small_ledge_seconds: float = 0.0

var can_move: bool = false

var _footstep_timer := 0.0
var _footstep_stream: AudioStream
var _ground_layers: Array[TileMapLayer] = []


func _ready() -> void :	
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
				if player.consume_stamina():
					tool.emit()
			if type == DataTypes.ItemType.Melee:
				melee.emit()
			if type == DataTypes.ItemType.Ranged:
				if not timer.is_stopped():
					return
				if stack.current_ammo <= 0:
					reload(stack)
					return
				range.emit()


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


func reload(stack: ItemStack) -> void :
	timer.start(stack.item.reload_cooldown)
	if reload_sound != null:
		SoundManager.play_sound(reload_sound)
	await timer.timeout
	stack.current_ammo = stack.item.max_ammo
	InventoryManager.updated_inventory.emit()


func _enter_state() -> void :
	if SessionState.cinematic_stack_size == 0 and can_move:
		input_vector = Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")


func _physics_process(delta: float) -> void :
	if player.carrying_range:
		animation_director.direction = player.aim
	if input_vector != Vector2.ZERO:
		if not player.carrying_range:
			animation_director.direction = input_vector
		player.velocity = player.velocity.move_toward(input_vector * GameState.player_stat.base_speed, player.acceleration * delta)
		animation_director.play(&"walk")
		_tick_footstep(delta)
	else:
		player.velocity = player.velocity.move_toward(Vector2.ZERO, player.friction * delta)
		animation_director.play(&"idle")
		_footstep_timer = 0.0
		_stop_footstep()


func _exit_state() -> void:
	_footstep_timer = 0.0
	_stop_footstep()


func _tick_footstep(delta: float) -> void:
	_footstep_timer -= delta
	if _footstep_timer > 0.0:
		return
	_footstep_timer = FOOTSTEP_INTERVAL
	if _ground_layers.is_empty():
		_ground_layers = TileUtils.ground_layers(player.owner)
	var terrain := TileUtils.terrain_at(_ground_layers, player.global_position)
	_footstep_stream = FOOTSTEP_BY_TERRAIN.get(terrain, FOOTSTEP)
	SoundManager.play_sound(_footstep_stream)


func _stop_footstep() -> void:
	if _footstep_stream == null:
		return
	SoundManager.stop_sound(_footstep_stream)
	_footstep_stream = null

class_name HomeSteader extends CharacterBody

const FARM_SCENE := "uid://deds4mbi0mofn"
const FARM_SPAWN := &"house_door"
const DEATH_GOLD_PENALTY := 500
const THIRST = preload("uid://mewgpqlifgrg")

@onready var melee_state: StateMachineState = $StateMachine/MeleeState
@onready var tool_state: StateMachineState = $StateMachine/ToolState
@onready var range_sprite: Sprite2D = $Sprite/Range
@onready var attack_box: AttackBox = $Sprite/Weapon/AttackBox

var swinging := false
var armed := false
var dead := false
var aim := Vector2.DOWN
var carrying_range: bool

var time_passed: float = 0.0


func _after_ready() -> void:
	
	# 자고 일어났을때 배고픔 목마름 까는거 생각해야함
	TimeManager.hour_passed.connect(_on_hour_passed)
	GameState.player_stat.hunger_changed.connect(_on_hunger_changed)
	GameState.player_stat.thirst_changed.connect(_on_thirst_changed)

	GameState.player_stat.health_depleted.connect(_on_health_depleted)
	InventoryManager.stack_selected.connect(_on_selected_changed.unbind(1))
	InventoryManager.updated_inventory.connect(_on_selected_changed)
	_on_selected_changed()
	_on_hunger_changed(GameState.player_stat.hunger, 100)
	
func _on_hunger_changed(cur_hunger: int, max_hunger: int) -> void:
	# 50퍼 아래일때 경고메시지
	# 0퍼일때 주기적으로 체력 닳게	
	if cur_hunger == 0:
		var found = false
		for item in GameState.status_effects:
			if item["name"] == "Hunger":
				found = true
		if found:
			return

		GameState.status_effects.append({
			"name": "Hunger",
			"type": "minus",
			"affected_stat": "health",
			"amount": 2,
			"duration": -1
		})
		
	else: 
		for item in GameState.status_effects:
			if item["name"] == "Hunger":
				GameState.status_effects.erase(item)

func _on_thirst_changed() -> void:
	# 50퍼 아래일때 경고메시지
	# 0퍼일때 주기적으로 체력 닳게
	pass
	
func _on_hunger_depleted() -> void:
	#GameState.player_buffs.append()
	pass
	
func _on_hour_passed() -> void:
	var stat = GameState.player_stat
	stat.hunger -= 2
	stat.thirst -= 4
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"hit"):
		var stack = GameState.get_selected_slot()
		if is_instance_valid(stack) and stack.item.item_type == DataTypes.ItemType.Placeable:
			CursorActions.place_object(stack.item)

	if event.is_action_pressed(&"interact"):
		var stack = GameState.get_selected_slot()
		if is_instance_valid(stack) and stack.item.item_type == DataTypes.ItemType.Consumable:
			InventoryActions.consume(GameState.selected_slot)
		if is_instance_valid(SessionState.target_dict.object):
			InteractActions.interact()

func _on_selected_changed() -> void:
	var stack := GameState.get_selected_slot()
	if is_instance_valid(stack) == false:
		return
	var carrying_melee = stack.item.item_type == DataTypes.ItemType.Melee
	carrying_range = is_instance_valid(stack) and stack.item.item_type == DataTypes.ItemType.Ranged
	range_sprite.visible = carrying_range
	if carrying_range:
		range_sprite.texture = stack.item.item_texture
		range_sprite.position = Vector2(5, 0)
	elif carrying_melee:
		attack_box.damage = stack.item.melee_damage
		attack_box.knockbox_power = stack.item.melee_knockback

func _update_aim() -> void:
	var v: Vector2
	if InputHelper.device == InputHelper.DEVICE_KEYBOARD:
		v = get_global_mouse_position() - range_sprite.global_position
	else:
		v = Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")
	if v != Vector2.ZERO:
		aim = v.normalized()
	range_sprite.rotation = aim.angle()
	range_sprite.flip_v = aim.x < 0
	range_sprite.show_behind_parent = aim.y < 0

func _on_health_depleted() -> void:
	if dead:
		return
	dead = true
	swinging = false
	velocity = Vector2.ZERO
	state_machine.enter("acting_state")
	animation_director.play("die")

	await animation_director.animation_finished
	TransitionManager.transition_covered.connect(_on_death_covered, CONNECT_ONE_SHOT)
	TransitionManager.go_to_scene(FARM_SCENE, FARM_SPAWN)

func _on_death_covered() -> void:
	GameState.player_stat.health = GameState.player_stat.current_max_health
	GameState.player_stat.stamina = GameState.player_stat.current_max_stamina
	GameState.player_stat.hunger = GameState.player_stat.current_max_hunger
	GameState.player_stat.thirst = GameState.player_stat.current_max_thirst

	GameState.player_stat.gold -= DEATH_GOLD_PENALTY
	
func consume_stamina() -> bool:
	var cost = 1
	if GameState.player_stat.stamina < cost:
		SoundManager.play_sound(preload("uid://bfn8rb5h0rk32"))
		SignalBus.toast_requested.emit(THIRST, "You need stamina!")
		return false
	else:
		GameState.player_stat.stamina -= cost
		return true

func _on_moving_meleeing() -> void :
	state_machine.enter("melee_state")

func _on_melee_finished() -> void:
	state_machine.enter("moving_state")
	
func _on_moving_range() -> void:
	state_machine.enter("range_state")

func _on_range_finished() -> void:
	state_machine.enter("moving_state")

func _on_moving_tool() -> void:
	state_machine.enter("tool_state")
		
func _on_tool_finished() -> void:
	var stack := GameState.get_selected_slot()
	if is_instance_valid(stack) and CursorActions.use_tool(stack.item):
		CursorActions.update_farm_tilemap()
	stack = GameState.get_selected_slot()
	if Input.is_action_pressed(&"hit") and is_instance_valid(stack) and stack.item.item_type == DataTypes.ItemType.Tool:
		if consume_stamina():
			tool_state._enter_state()
			return
	state_machine.enter("moving_state")

func _process(_delta: float) -> void:
	if carrying_range:
		_update_aim()
	if SessionState.cursor_freeze == false:
		CursorActions.set_target_dict($CollisionShape2D.global_position)
	time_passed += _delta
	if time_passed >= 1.0:
		time_passed -= 1.0
		for item in GameState.status_effects:
			if item["name"] == "Hunger":
				GameState.player_stat.health -= 1

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	move_and_slide()

func _on_hit_box_attacked(attack_box: AttackBox) -> void:
	if dead:
		return
	state_machine.enter("hurting_state")
	knockback = attack_box.get_knockback(self)
	StatActions.change_health(-attack_box.damage)
	var camera := Camera.get_current()
	if camera != null:
		camera.add_small_shake()


func _on_hurting_finished() -> void:
	if dead:
		return
	state_machine.enter("moving_state")

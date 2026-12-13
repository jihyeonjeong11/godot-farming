extends StateMachineState


signal finished()


const FRICTION: int = 800
const LUNGE_FORCE: int = 150
const SHOOT_ANIMATION := &"range/shoot"


@export var projectile_scene: PackedScene
@export var firing_effect_scene: PackedScene
@export var animation_director: AnimationDirector
@export var projectile_speed: float = 240
@export var muzzle_distance: float = 13
@export var shooting_sound: AudioStream

@onready var player: HomeSteader = owner as HomeSteader

@onready var timer: Timer = $"../../Timer"

var shooting := false


func _ready() -> void :
	animation_director.animation_finished.connect(_on_animation_finished)


func _enter_state() -> void :
	var input_vector: Vector2 = Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")
	if input_vector.length() > 0:
		owner.velocity = input_vector * LUNGE_FORCE
	if animation_director.has_animation(SHOOT_ANIMATION):
		shooting = true
		animation_director.direction = player.aim
		animation_director.play(SHOOT_ANIMATION, true)
		return
	fire_projectile()
	finished_firing_projectile()


func _physics_process(delta: float) -> void :
	owner.velocity = owner.velocity.move_toward(Vector2.ZERO, FRICTION * delta)


func _on_animation_finished(_animation_name: String) -> void :
	if not shooting:
		return
	shooting = false
	finished.emit()


func _exit_state() -> void :
	shooting = false
	owner.velocity = Vector2.ZERO


func fire_projectile() -> void :
	var stack := GameState.get_selected_slot()
	if not is_instance_valid(stack) or stack.current_ammo <= 0:
		return
	stack.current_ammo -= 1
	InventoryManager.updated_inventory.emit()

	if shooting_sound != null:
		SoundManager.play_sound_with_pitch(shooting_sound, randf_range(0.9, 1.1))

	var muzzle := player.range_sprite.global_position + player.aim * muzzle_distance

	if firing_effect_scene != null:
		var effect := firing_effect_scene.instantiate() as Node2D
		owner.add_child(effect)
		effect.global_position = muzzle

	if projectile_scene == null or not is_inside_tree():
		return
	var projectile := projectile_scene.instantiate() as Projectile
	get_tree().current_scene.add_child(projectile)
	projectile.attack_box.damage = stack.item.melee_damage
	projectile.attack_box.knockbox_power = stack.item.melee_knockback
	projectile.global_position = Vector2(muzzle.x, owner.global_position.y + player.aim.y * muzzle_distance)
	projectile.sprite.position.y = muzzle.y - projectile.global_position.y
	projectile.sprite.rotation = player.aim.angle()
	projectile.velocity = player.aim * projectile_speed

	timer.start(stack.item.range_cooldown)


func finished_firing_projectile() -> void :
	finished.emit.call_deferred()

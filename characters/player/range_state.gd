extends StateMachineState


signal finished()


const FRICTION: int = 800
const SHOOT_ANIMATION := &"range/shoot"


@export var projectile_scene: PackedScene
@export var firing_effect_scene: PackedScene
@export var animation_director: AnimationDirector
@export var projectile_speed: float = 240
@export var muzzle_distance: float = 13
@export var shooting_sound: AudioStream
@export var empty_sound: AudioStream

@onready var player: HomeSteader = owner as HomeSteader


func _enter_state() -> void :
	var stack := GameState.get_selected_slot()
	if not is_instance_valid(stack) or stack.current_ammo <= 0:
		if empty_sound != null:
			SoundManager.play_sound(empty_sound)
		finished_firing_projectile()
		return
	if animation_director.has_animation(SHOOT_ANIMATION):
		animation_director.direction = player.aim
		animation_director.play(SHOOT_ANIMATION, true)
		return
	fire_projectile()
	finished_firing_projectile()


func _physics_process(delta: float) -> void :
	owner.velocity = owner.velocity.move_toward(Vector2.ZERO, FRICTION * delta)


func _exit_state() -> void :
	owner.velocity = Vector2.ZERO


func fire_projectile() -> void :
	var stack := GameState.get_selected_slot()
	if not is_instance_valid(stack) or stack.current_ammo <= 0:
		return
	#stack.current_ammo -= 1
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


func finished_firing_projectile() -> void :
	finished.emit.call_deferred()

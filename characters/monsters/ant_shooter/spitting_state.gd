class_name SpittingState extends StateMachineState


signal finished()


const SPIT_ANIMATION := &"spit/spit"


@export var animation_director: AnimationDirector
@export var player_detector: PlayerDetector
@export var projectile_scene: PackedScene
@export var projectile_speed: float = 140
@export var muzzle_distance: float = 8
@export var cooldown: float = 1.2
@export var spit_sound: AudioStream

var spitting := false
var cooldown_timer := Timer.new()


func _ready() -> void:
	cooldown_timer.one_shot = true
	add_child(cooldown_timer)
	animation_director.animation_finished.connect(_on_animation_finished)


func _enter_state() -> void:
	owner.velocity = Vector2.ZERO
	animation_director.play("idle")


func _exit_state() -> void:
	spitting = false


func _physics_process(_delta: float) -> void:
	if spitting:
		return
	if not owner.is_player_in_spit_range():
		finished.emit()
		return
	animation_director.look_in_direction_of(player_detector.player.global_position)
	if cooldown_timer.is_stopped():
		spitting = true
		animation_director.play(SPIT_ANIMATION, true)


func _on_animation_finished(animation_name: String) -> void:
	if not spitting or animation_name != SPIT_ANIMATION:
		return
	spitting = false
	cooldown_timer.start(cooldown)
	animation_director.play("idle")


func spit() -> void:
	if not spitting or projectile_scene == null or not is_inside_tree():
		return
	var player := player_detector.player
	if not is_instance_valid(player):
		return

	if spit_sound != null:
		SoundManager.play_sound_with_pitch(spit_sound, randf_range(0.9, 1.1))

	var aim: Vector2 = owner.global_position.direction_to(player.global_position)
	var muzzle: Vector2 = animation_director.global_position + aim * muzzle_distance
	var projectile := projectile_scene.instantiate() as Projectile
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = Vector2(muzzle.x, owner.global_position.y + aim.y * muzzle_distance)
	projectile.sprite.position.y = muzzle.y - projectile.global_position.y
	projectile.sprite.rotation = aim.angle()
	projectile.velocity = aim * projectile_speed

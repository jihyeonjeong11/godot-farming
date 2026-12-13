class_name Projectile extends CharacterBody2D


@onready var sprite: Sprite2D = $Sprite
@onready var attack_box: AttackBox = $AttackBox
@onready var screen_notifier: VisibleOnScreenNotifier2D = $ScreenNotifier


func _ready() -> void :
	attack_box.attacked.connect(_on_attack_box_attacked)
	screen_notifier.screen_exited.connect(queue_free)


func _physics_process(delta: float) -> void :
	if move_and_collide(velocity * delta):
		queue_free()


func _on_attack_box_attacked(_hit_box: HitBox) -> void :
	queue_free()

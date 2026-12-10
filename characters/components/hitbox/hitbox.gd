class_name HitBox extends Area2D


signal hit(attack_box: AttackBox)

signal attacked(attack_box: AttackBox)

@export var impact_scene: PackedScene

@export var invulnerability_seconds: float = 0.0
@export var invulnerability_blinking_sprite: Sprite2D
@export var sound: AudioStream
@export var disabled: bool

var sprite_material: Material = null

@onready var invulnerability_blinker: AnimationPlayer = $InvulnerabilityBlinker
@onready var invulnerability_timer: Timer = $InvulnerabilityTimer

var is_invulnerable: bool:
	set(value):
		is_invulnerable = value
		if not is_node_ready():
			return
		if is_invulnerable:
			if is_instance_valid(invulnerability_blinking_sprite) and sprite_material == null:
				sprite_material = invulnerability_blinking_sprite.material
				invulnerability_blinking_sprite.material = material
			invulnerability_blinker.play("blink")
			set_deferred("monitoring", false)
		else:
			blink(0)
			if is_instance_valid(invulnerability_blinking_sprite):
				invulnerability_blinking_sprite.material = sprite_material
				sprite_material = null
			invulnerability_timer.stop()
			invulnerability_blinker.play("stop")
			set_deferred("monitoring", true)


func _ready() -> void:
	if is_instance_valid(invulnerability_blinking_sprite):
		sprite_material = invulnerability_blinking_sprite.material
	is_invulnerable = false
	area_entered.connect(_on_hit_box_area_entered)


func make_temporarily_invulnerable() -> void:
	is_invulnerable = true
	invulnerability_timer.start(invulnerability_seconds)


func blink(amount: float) -> void:
	material.set_shader_parameter("amount", amount)


func _on_invulnerability_timer_timeout() -> void:
	is_invulnerable = false
	

func _on_hit_box_area_entered(attack_box: AttackBox) -> void :
	if is_instance_valid(impact_scene) and is_inside_tree():
		var impact_effect = impact_scene.instantiate()
		get_tree().current_scene.add_child(impact_effect)
		impact_effect.z_index = owner.z_index + 1
		impact_effect.global_position = owner.global_position.move_toward(attack_box.global_position, 2) + Vector2(randf_range(-5, 5), randf_range(-5, 5))

	hit.emit(attack_box)
#
	if is_invulnerable or disabled: return
#
	if is_instance_valid(sound):
		SoundManager.play_sound(sound)
#
	attacked.emit(attack_box)
	#attack_box.attacked.emit(self)
	if invulnerability_seconds > 0:
		make_temporarily_invulnerable()

class_name AttackBox extends Area2D


signal attacked(hit_box: HitBox)


const MELEE = "Melee"
const EXPLOSION = "Explosion"
const PROJECTILE = "Projectile"


@export_enum(MELEE, EXPLOSION, PROJECTILE) var type: String = MELEE
@export var damage: int = 5
@export var knockbox_power: float = 1.5
@export var disabled: bool = false:
	set(value):
		disabled = value
		if value:
			off()
		else:
			on()


func on() -> void:
	set_deferred("monitorable", true)
	set_deferred("monitoring", true)


func off() -> void:
	set_deferred("monitorable", false)
	set_deferred("monitoring", false)


func get_knockback(body: Node2D) -> Vector2:
	return global_position.direction_to(body.global_position).normalized() * 100 * knockbox_power

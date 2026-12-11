@icon("./monster.svg")


class_name Monster extends CharacterBody


signal defeated()

@export var is_actor: bool = false
@export var knockback_multiplier: float = 1.0
@export var loot_pool: Array[LootData]

var attacked_from_direction: Vector2 = Vector2.INF

@onready var health: Health = $Health
@onready var hit_box: HitBox = %HitBox


func reset_state() -> void:
	state_machine.enter_default()


func _on_hurting_state_finished() -> void:
	state_machine.enter_default()
	if attacked_from_direction.length_squared() < INF:
		animation_director.direction = attacked_from_direction


func _on_hit_box_attacked(attack_box: AttackBox) -> void:
	attacked_from_direction = global_position.direction_to(attack_box.global_position)
	knockback = attack_box.get_knockback(self) * knockback_multiplier

	health.hit_points -= attack_box.damage
	if health.hit_points > 0:
		state_machine.enter("hurting_state")
	else:
		state_machine.enter("defeated_state")


func _on_defeated_state_finished() -> void:
	LootActions.drop_loot(loot_pool, global_position)
	defeated.emit()

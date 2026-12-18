class_name ToolEffects extends RefCounted

const HIT_EFFECT := preload("res://utils/effects/hit_effect.tscn")
const WATER_EFFECT := preload("res://utils/effects/water_effect.tscn")


static func spawn(tool: DataTypes.Tools, pos: Vector2) -> void:
	var scene := WATER_EFFECT if tool == DataTypes.Tools.WaterCrops else HIT_EFFECT
	var effect := scene.instantiate() as Node2D
	effect.global_position = pos
	(Engine.get_main_loop() as SceneTree).current_scene.add_child(effect)

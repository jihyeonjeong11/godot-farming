@tool
class_name AntMound extends WorldObject

const ANT_SCENE := preload("res://characters/monsters/ant/ant.tscn")
const SHAKE_SHADER := preload("res://shaders/object_shake.gdshader")
const SHAKE_INTENSITY := 2.0
const SHAKE_SPEED := 22.0
const SHAKE_DURATION := 0.3
const COLLAPSE_FRAME_X := [96, 128, 160]
const COLLAPSE_ROW_OFFSET := 32
const COLLAPSE_FRAME_TIME := 0.12
const COLLAPSE_HOLD := 0.4
const FADE_DURATION := 0.25

@export var ant_count := 3
@export var min_spawn_distance := 56.0
@export var max_spawn_distance := 88.0
@export_range(0.0, 1.0) var hit_spawn_chance := 0.1

@onready var sounds: AudioStreamPlayer2D = $Sounds
@onready var collision_shape_2d: CollisionShape2D = $StaticBody2D/CollisionShape2D

var shake_tween: Tween
var is_collapsing := false


func default_state() -> Dictionary:
	return {
		"health": data.max_health,
	}


func _ready() -> void:
	super()
	if Engine.is_editor_hint() or data == null:
		return
	_setup_shake()
	spawn_ants.call_deferred()


func is_deleting() -> bool:
	return is_collapsing


func on_hit(tool: DataTypes.Tools, damage: int) -> void:
	if is_collapsing:
		return
	if on_hit_sound != null:
		sounds.stream = on_hit_sound
		sounds.play()
	if randf() < hit_spawn_chance:
		spawn_ant(randf() * TAU)
	if damage >= state["health"]:
		destroy()
	else:
		state["health"] -= damage
		play_shake()


func destroy() -> void:
	await play_collapse()
	LootActions.drop_loot(data.loot_pool, global_position)
	SnapshotActions.remove(self)
	remove_from_group(&"object")
	collision_shape_2d.set_deferred("disabled", true)


func play_shake() -> void:
	var shake_material := sprite.material as ShaderMaterial
	if shake_material == null:
		return
	if shake_tween != null and shake_tween.is_valid():
		shake_tween.kill()
	shake_material.set_shader_parameter("shake_intensity", SHAKE_INTENSITY)
	shake_tween = create_tween()
	shake_tween.tween_property(shake_material, "shader_parameter/shake_intensity", 0.0, SHAKE_DURATION).set_ease(Tween.EASE_OUT)


func play_collapse() -> void:
	is_collapsing = true
	if shake_tween != null and shake_tween.is_valid():
		shake_tween.kill()
	sprite.material = null
	var base := sprite.texture as AtlasTexture
	var tween := create_tween()
	if base != null:
		for x in COLLAPSE_FRAME_X:
			var frame := AtlasTexture.new()
			frame.atlas = base.atlas
			frame.region = Rect2(Vector2(x, base.region.position.y + COLLAPSE_ROW_OFFSET), base.region.size)
			tween.tween_callback(sprite.set_texture.bind(frame))
			tween.tween_interval(COLLAPSE_FRAME_TIME)
	tween.tween_interval(COLLAPSE_HOLD)
	tween.tween_property(sprite, "modulate:a", 0.0, FADE_DURATION)
	tween.tween_callback(queue_free)
	await tween.finished


func _setup_shake() -> void:
	if sprite.texture == null:
		return
	var shake_material := ShaderMaterial.new()
	shake_material.shader = SHAKE_SHADER
	shake_material.set_shader_parameter("base_y", 0.0)
	shake_material.set_shader_parameter("bend_height", maxf(sprite.texture.get_height(), 1.0))
	shake_material.set_shader_parameter("shake_speed", SHAKE_SPEED)
	shake_material.set_shader_parameter("shake_intensity", 0.0)
	sprite.material = shake_material


func spawn_ants() -> void:
	for i in ant_count:
		spawn_ant(TAU * (i + randf_range(0.2, 0.8)) / ant_count)


func spawn_ant(angle: float) -> void:
	var parent := get_parent() as Node2D
	var ant := ANT_SCENE.instantiate() as Node2D
	var offset := Vector2.from_angle(angle) * randf_range(min_spawn_distance, max_spawn_distance)
	ant.position = parent.to_local(global_position + offset)
	parent.add_child.call_deferred(ant)

extends Node2D

const STATES := ["idle", "walk", "carry", "swing"]
const DIRS := ["down", "right", "left", "up"]

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var tool_sprite: AnimatedSprite2D = $Tool
@onready var grid: GridContainer = $UI/Panel/Grid
@onready var info: Label = $UI/Panel/Info


func _ready() -> void:
	grid.columns = DIRS.size()
	for state in STATES:
		for dir in DIRS:
			var anim: String = state + "_" + dir
			var button := Button.new()
			button.text = anim
			button.pressed.connect(_play.bind(anim))
			grid.add_child(button)
	for tool_name in ["axe", "pickaxe", "hoe", "handle"]:
		for dir in DIRS:
			var button := Button.new()
			button.text = "swing_%s_%s" % [tool_name, dir]
			button.pressed.connect(_play_with_tool.bind(dir, tool_name))
			grid.add_child(button)
	sprite.frame_changed.connect(_sync_tool)
	_play("idle_down")


func _play(anim: String) -> void:
	tool_sprite.stop()
	tool_sprite.hide()
	sprite.stop()
	sprite.play(anim)


func _play_with_tool(dir: String, tool_name: String) -> void:
	_play("swing_" + dir)
	tool_sprite.show()
	tool_sprite.animation = "tool_%s_%s" % [tool_name, dir]
	_sync_tool()


func _sync_tool() -> void:
	if tool_sprite.visible:
		tool_sprite.frame = sprite.frame


func _process(_delta: float) -> void:
	info.text = "%s  frame %d/%d" % [sprite.animation, sprite.frame, sprite.sprite_frames.get_frame_count(sprite.animation)]

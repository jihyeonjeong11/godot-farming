extends Node2D

const STATES := ["idle", "walk", "carry", "swing"]
const DIRS := ["down", "right", "left", "up"]

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var tool_sprite: Sprite2D = $Sprite/Tool
@onready var tool_anim: AnimationPlayer = $Sprite/ToolAnim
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
	_play("idle_down")


func _play(anim: String) -> void:
	tool_anim.stop()
	tool_sprite.hide()
	sprite.stop()
	sprite.play(anim)


func _play_with_tool(dir: String, tool_name: String) -> void:
	var rows := {"axe": 0, "pickaxe": 1, "hoe": 2, "handle": 3}
	tool_anim.stop()
	sprite.stop()
	tool_sprite.region_rect = Rect2(768, rows[tool_name] * 32, 160, 32)
	tool_anim.play("swing_" + dir)


func _process(_delta: float) -> void:
	info.text = "%s  frame %d/%d" % [sprite.animation, sprite.frame, sprite.sprite_frames.get_frame_count(sprite.animation)]

extends CharacterBody2D

@export var speed := 150.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var tool_sprite: Sprite2D = $Sprite/Tool
@onready var tool_anim: AnimationPlayer = $Sprite/ToolAnim

var facing := "down"
var swinging := false
var tool_index := 0


func _ready() -> void:
	tool_anim.animation_finished.connect(_on_swing_finished)
	_set_tool(0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.keycode
		if key >= KEY_1 and key <= KEY_4:
			_set_tool(key - KEY_1)
			return
	if event.is_action_pressed("hit") and not swinging:
		swinging = true
		velocity = Vector2.ZERO
		sprite.stop()
		tool_anim.play("swing_" + facing)


func _set_tool(index: int) -> void:
	tool_index = index
	tool_sprite.region_rect = Rect2(768, index * 32, 160, 32)


func _physics_process(_delta: float) -> void:
	if swinging:
		return
	var input := Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	velocity = input * speed
	move_and_slide()
	if input == Vector2.ZERO:
		sprite.play("idle_" + facing)
		return
	if absf(input.x) > absf(input.y):
		facing = "right" if input.x > 0.0 else "left"
	else:
		facing = "down" if input.y > 0.0 else "up"
	sprite.play("walk_" + facing)


func _on_swing_finished(_anim: StringName) -> void:
	swinging = false
	tool_sprite.hide()
	sprite.play("idle_" + facing)

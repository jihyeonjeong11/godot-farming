extends CharacterBody2D

@export var speed := 150.0

@onready var sprite: AnimatedSprite2D = $Sprite

var facing := "down"
var chopping := false


func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("hit") and not chopping:
		chopping = true
		velocity = Vector2.ZERO
		sprite.play("axe_" + facing)


func _physics_process(_delta: float) -> void:
	if chopping:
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


func _on_animation_finished() -> void:
	if sprite.animation.begins_with("axe_"):
		chopping = false
		sprite.play("idle_" + facing)

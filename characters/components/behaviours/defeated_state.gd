class_name DefeatedState extends StateMachineState


signal finished()


@export var animation_director: AnimationDirector
@export var hit_box: HitBox
@export var only_hide: bool = false

var timer: Timer = Timer.new()


func _ready() -> void:
	add_child(timer)
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)


func _enter_state() -> void:
	hit_box.disabled = true
	if animation_director.has_animation("die"):
		animation_director.play("die", true)
		await animation_director.animation_finished
		_on_timer_timeout()
	elif hit_box.invulnerability_seconds > 0:
		timer.start(hit_box.invulnerability_seconds)
		if animation_director.has_animation("hurt"):
			animation_director.play("hurt")
	else:
		_on_timer_timeout()


func _physics_process(delta: float) -> void:
	owner.velocity = owner.velocity.move_toward(Vector2.ZERO, owner.friction * delta)


func _on_timer_timeout() -> void:
	finished.emit()

	if only_hide:
		owner.hide()
	else:
		owner.queue_free()

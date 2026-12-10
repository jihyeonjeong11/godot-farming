class_name HurtingState extends StateMachineState


signal finished()


@export var animation_director: AnimationDirector
@export var hit_box: HitBox
@export var duration: float = 0.2


var timer: Timer = Timer.new()


func _ready() -> void:
	add_child(timer)
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)

	if is_instance_valid(hit_box):
		duration = hit_box.invulnerability_seconds


func _enter_state() -> void:
	animation_director.play("hurt")
	timer.start(duration)


func _exit_state() -> void:
	timer.stop()


func _on_timer_timeout() -> void:
	finished.emit()

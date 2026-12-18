class_name OneShotParticles extends CPUParticles2D


func _ready() -> void:
	finished.connect(queue_free)
	restart()

@icon("./health.svg")

class_name Health extends Node


signal changed()


@export var hit_points: int = 1:
	set(value):
		if hit_points != value:
			hit_points = value
			changed.emit()
	get:
		return hit_points

@onready var max_hit_points: int = hit_points


func normalized() -> float:
	return 1.0 * hit_points / max_hit_points
